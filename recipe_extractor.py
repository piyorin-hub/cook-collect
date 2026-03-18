"""
Recipe extractor using Claude API.
Supports YouTube (via transcript) and general web pages (via HTML scraping).
"""

import re
import json
import anthropic
import requests
from bs4 import BeautifulSoup

client = anthropic.Anthropic()

# ── YouTube helpers ─────────────────────────────────────────────────────────

def get_youtube_video_id(url: str) -> str | None:
    patterns = [
        r"(?:youtube\.com/watch\?v=|youtu\.be/)([^&\n?#]+)",
        r"youtube\.com/shorts/([^&\n?#]+)",
    ]
    for p in patterns:
        m = re.search(p, url)
        if m:
            return m.group(1)
    return None


def get_youtube_transcript(video_id: str) -> str | None:
    """Try to fetch transcript in Japanese first, then English, then any language."""
    try:
        from youtube_transcript_api import (
            YouTubeTranscriptApi,
            NoTranscriptFound,
            TranscriptsDisabled,
        )
    except ImportError:
        return None

    # Try preferred languages directly
    try:
        entries = YouTubeTranscriptApi.get_transcript(
            video_id, languages=["ja", "ja-JP", "en", "en-US", "en-GB"]
        )
        return " ".join(e["text"] for e in entries)
    except Exception:
        pass

    # Fall back to any available transcript
    try:
        tlist = YouTubeTranscriptApi.list_transcripts(video_id)
        for t in tlist:
            entries = t.fetch()
            return " ".join(e["text"] for e in entries)
    except Exception:
        return None


# ── Web page helpers ─────────────────────────────────────────────────────────

_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36"
    ),
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "ja,en;q=0.9",
}


def get_web_content(url: str) -> str:
    r = requests.get(url, headers=_HEADERS, timeout=15)
    r.raise_for_status()
    r.encoding = r.apparent_encoding or "utf-8"

    soup = BeautifulSoup(r.text, "lxml")
    for tag in soup(["script", "style", "nav", "footer", "aside", "header", "iframe", "noscript"]):
        tag.decompose()

    text = soup.get_text(separator="\n", strip=True)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text[:15000]


# ── Claude extraction ────────────────────────────────────────────────────────

_SYSTEM = (
    "あなたはレシピ抽出の専門家です。"
    "与えられたコンテンツからレシピ情報を正確に抽出し、指定されたJSON形式で返します。"
    "情報がない項目は空文字や空配列で返してください。"
)

_PROMPT = """以下のコンテンツからレシピを抽出してください。

{content}

必ず以下のJSON形式のみで回答してください（コードブロック・説明文は不要）:
{{
  "title": "レシピ名",
  "servings": "人数（例: 2人分）",
  "time": "調理時間（例: 30分）",
  "ingredients": [
    {{"name": "材料名", "amount": "分量（例: 200g）"}}
  ],
  "steps": [
    "調理手順の説明"
  ],
  "tips": ["コツやポイント（なければ空配列）"]
}}"""


def _call_claude(content: str) -> dict:
    response = client.messages.create(
        model="claude-opus-4-6",
        max_tokens=4096,
        system=_SYSTEM,
        messages=[{"role": "user", "content": _PROMPT.format(content=content)}],
    )

    text = next((b.text for b in response.content if b.type == "text"), "").strip()

    # Strip markdown code fences if present
    text = re.sub(r"^```(?:json)?\s*", "", text)
    text = re.sub(r"\s*```$", "", text)

    # Try direct parse, then fallback to regex extraction
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        m = re.search(r"\{[\s\S]*\}", text)
        if m:
            return json.loads(m.group())
        raise ValueError("Claude response did not contain valid JSON")


# ── Public API ───────────────────────────────────────────────────────────────

def extract_recipe(url: str) -> dict:
    """
    Extract a structured recipe from a URL.

    Returns a dict with keys: title, servings, time, ingredients, steps, tips,
    source_url, source_type — or {"error": "..."} on failure.
    """
    video_id = get_youtube_video_id(url)

    if video_id:
        raw = get_youtube_transcript(video_id)
        if not raw:
            return {
                "error": (
                    "YouTubeの字幕・テキストが見つかりませんでした。"
                    "字幕が無効になっている動画はサポートしていません。"
                )
            }
        content = f"[YouTube動画の字幕テキスト]\n{raw}"
        source_type = "YouTube"
    else:
        try:
            content = f"[Webページのテキスト]\n{get_web_content(url)}"
            source_type = "Web"
        except requests.RequestException as exc:
            return {"error": f"ページの取得に失敗しました: {exc}"}

    try:
        recipe = _call_claude(content)
    except (ValueError, json.JSONDecodeError) as exc:
        return {"error": f"レシピの解析に失敗しました: {exc}"}
    except anthropic.APIError as exc:
        return {"error": f"AI APIエラー: {exc}"}

    recipe["source_url"] = url
    recipe["source_type"] = source_type
    return recipe
