import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as htmlParser;
import 'package:html/dom.dart';

/// Webページからテキストコンテンツを抽出するサービス
class WebExtractor {
  static const _timeout = Duration(seconds: 15);

  /// URLからメインコンテンツを取得
  static Future<ExtractedContent> extract(String url) async {
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
              'Accept': 'text/html,application/xhtml+xml,*/*',
              'Accept-Language': 'ja,en;q=0.9',
            },
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final document = htmlParser.parse(utf8.decode(response.bodyBytes));
      return _parseDocument(document, url);
    } catch (e) {
      throw Exception('ページの取得に失敗しました: $e');
    }
  }

  static ExtractedContent _parseDocument(Document document, String url) {
    // タイトル取得
    final title = _extractTitle(document);

    // OGPサムネイル取得
    final thumbnail = _extractOgpThumbnail(document);

    // JSON-LD構造化データからレシピ情報を試みる
    final jsonLdRecipe = _extractJsonLdRecipe(document);
    if (jsonLdRecipe != null) {
      return ExtractedContent(
        title: jsonLdRecipe['name'] ?? title,
        rawText: _buildRawTextFromJsonLd(jsonLdRecipe),
        thumbnailUrl: jsonLdRecipe['image'] is String
            ? jsonLdRecipe['image']
            : (jsonLdRecipe['image'] is List
                ? jsonLdRecipe['image'].first
                : thumbnail),
        structuredData: jsonLdRecipe,
      );
    }

    // 通常のHTMLからテキスト抽出
    _removeUnwantedElements(document);
    final mainText = _extractMainText(document);

    return ExtractedContent(
      title: title,
      rawText: mainText,
      thumbnailUrl: thumbnail,
    );
  }

  static String _extractTitle(Document document) {
    // OGP title
    final ogTitle = document
        .querySelector('meta[property="og:title"]')
        ?.attributes['content'];
    if (ogTitle != null && ogTitle.isNotEmpty) return ogTitle;

    // h1
    final h1 = document.querySelector('h1')?.text.trim();
    if (h1 != null && h1.isNotEmpty) return h1;

    // title tag
    return document.querySelector('title')?.text.trim() ?? 'レシピ';
  }

  static String? _extractOgpThumbnail(Document document) {
    return document
        .querySelector('meta[property="og:image"]')
        ?.attributes['content'];
  }

  static Map<String, dynamic>? _extractJsonLdRecipe(Document document) {
    final scripts = document.querySelectorAll('script[type="application/ld+json"]');
    for (final script in scripts) {
      try {
        final data = jsonDecode(script.text);
        final items = data is List ? data : [data];
        for (final item in items) {
          if (item is Map && item['@type'] == 'Recipe') {
            return Map<String, dynamic>.from(item);
          }
        }
      } catch (_) {}
    }
    return null;
  }

  static String _buildRawTextFromJsonLd(Map<String, dynamic> data) {
    final buffer = StringBuffer();

    if (data['description'] != null) {
      buffer.writeln('【説明】');
      buffer.writeln(data['description']);
      buffer.writeln();
    }

    if (data['recipeIngredient'] is List) {
      buffer.writeln('【材料】');
      for (final ingredient in data['recipeIngredient']) {
        buffer.writeln('- $ingredient');
      }
      buffer.writeln();
    }

    if (data['recipeInstructions'] is List) {
      buffer.writeln('【手順】');
      int step = 1;
      for (final instruction in data['recipeInstructions']) {
        if (instruction is String) {
          buffer.writeln('$step. $instruction');
        } else if (instruction is Map) {
          buffer.writeln('$step. ${instruction['text'] ?? instruction['name'] ?? ''}');
        }
        step++;
      }
    }

    if (data['recipeYield'] != null) {
      buffer.writeln('\n【分量】${data['recipeYield']}人分');
    }
    if (data['totalTime'] != null) {
      buffer.writeln('【調理時間】${_parseDuration(data['totalTime'])}');
    }

    return buffer.toString();
  }

  static String _parseDuration(String isoDuration) {
    // ISO 8601 duration PT30M → 30分
    final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?');
    final match = regex.firstMatch(isoDuration);
    if (match == null) return isoDuration;
    final hours = match.group(1);
    final minutes = match.group(2);
    if (hours != null && minutes != null) return '$hours時間$minutes分';
    if (hours != null) return '$hours時間';
    if (minutes != null) return '$minutes分';
    return isoDuration;
  }

  static void _removeUnwantedElements(Document document) {
    const selectors = [
      'script', 'style', 'nav', 'header', 'footer',
      'aside', '.ad', '.ads', '.advertisement', '.comment',
      '.sidebar', '[class*="banner"]', '[class*="popup"]',
    ];
    for (final selector in selectors) {
      for (final el in document.querySelectorAll(selector)) {
        el.remove();
      }
    }
  }

  static String _extractMainText(Document document) {
    // メインコンテンツ候補のセレクター（優先順）
    const contentSelectors = [
      'article', 'main', '[role="main"]',
      '.recipe', '.recipe-content', '#recipe',
      '.entry-content', '.post-content', '.article-body',
    ];

    for (final selector in contentSelectors) {
      final el = document.querySelector(selector);
      if (el != null) {
        final text = _cleanText(el.text);
        if (text.length > 200) return text;
      }
    }

    // フォールバック: body全体
    return _cleanText(document.body?.text ?? '');
  }

  static String _cleanText(String text) {
    return text
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();
  }
}

class ExtractedContent {
  final String title;
  final String rawText;
  final String? thumbnailUrl;
  final Map<String, dynamic>? structuredData;

  ExtractedContent({
    required this.title,
    required this.rawText,
    this.thumbnailUrl,
    this.structuredData,
  });
}
