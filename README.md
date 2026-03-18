# Cook Collect 🍳

YouTube・レシピサイト・SNSからレシピを自動抽出して管理するFlutterアプリ。

## 機能

| 機能 | 説明 |
|------|------|
| **URLから抽出** | YouTube・レシピサイト・X・Instagram・TikTokのURLからレシピを自動解析 |
| **材料一覧** | 分量・単位・グループ別に整理。チェックボックスで買い物リストとしても使用可 |
| **手順ナビ** | ステップごとのナビゲーション。コツ・ポイントも表示 |
| **保存・管理** | ローカルに保存。お気に入り・検索機能付き |
| **無料運用** | Gemini APIの無料枠(1500req/日)で動作 |

## アーキテクチャ

```
URL入力
  ↓
[URL検出] UrlDetector
  ↓
YouTube? → [YoutubeExtractor]  概要欄 + 字幕テキスト取得
Web?     → [WebExtractor]      HTML解析 / JSON-LD構造化データ
  ↓
[GeminiService]  gemini-1.5-flash で材料・手順を構造化抽出
  ↓
[RecipeRepository] Hive でローカル保存
  ↓
UI表示（材料タブ / 手順タブ）
```

## セットアップ

### 1. Gemini APIキーの取得（無料）

1. [Google AI Studio](https://aistudio.google.com/app/apikey) にアクセス
2. 「Create API key」をクリック
3. 取得したAPIキーをアプリの設定画面に入力

**無料枠:** 15リクエスト/分, 1,500リクエスト/日

### 2. ビルド・実行

```bash
flutter pub get
flutter run
```

## 使用パッケージ

| パッケージ | 用途 | 料金 |
|-----------|------|------|
| `google_generative_ai` | Gemini API でレシピ解析 | 無料枠あり |
| `youtube_explode_dart` | YouTube 概要欄・字幕取得 | 無料 |
| `html` | レシピサイトのHTML解析 | 無料 |
| `hive_flutter` | ローカルDB | 無料 |
| `http` | HTTP通信 | 無料 |

## 対応プラットフォーム

- Android (minSdk 21+)
- iOS (13+)
- Web

## ディレクトリ構成

```
lib/
├── main.dart                    # エントリーポイント
├── models/
│   ├── recipe.dart              # Recipe, Ingredient, CookingStep モデル
│   └── recipe.g.dart            # Hive アダプター（自動生成）
├── services/
│   ├── url_detector.dart        # URLからソースタイプ判定
│   ├── web_extractor.dart       # Webページからテキスト抽出
│   ├── youtube_extractor.dart   # YouTube 概要欄・字幕取得
│   ├── gemini_service.dart      # Gemini API でレシピ解析
│   └── recipe_repository.dart  # レシピの保存・取得
└── screens/
│   ├── home_screen.dart         # ホーム（レシピ一覧）
│   ├── add_recipe_screen.dart   # URL入力・抽出
│   ├── recipe_detail_screen.dart # レシピ詳細
│   └── settings_screen.dart     # APIキー設定
└── widgets/
    ├── recipe_card.dart         # レシピカード
    ├── ingredient_section.dart  # 材料セクション
    └── steps_section.dart       # 手順セクション
```
