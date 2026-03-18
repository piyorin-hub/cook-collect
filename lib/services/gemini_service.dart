import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/recipe.dart';

/// Google Gemini API を使ってテキストからレシピを構造化抽出するサービス
/// 無料枠: 15 req/分, 1500 req/日 (gemini-1.5-flash)
class GeminiService {
  static const _modelName = 'gemini-1.5-flash';

  final GenerativeModel _model;

  GeminiService(String apiKey)
      : _model = GenerativeModel(
          model: _modelName,
          apiKey: apiKey,
          generationConfig: GenerationConfig(
            temperature: 0.1,
            responseMimeType: 'application/json',
          ),
        );

  /// テキストからレシピを抽出してRecipeオブジェクトを返す
  Future<ParsedRecipe> parseRecipe(String contextText, String sourceTitle) async {
    final prompt = _buildPrompt(contextText, sourceTitle);

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text;
    if (text == null || text.isEmpty) {
      throw Exception('Geminiからの応答が空です');
    }

    try {
      final json = jsonDecode(_cleanJson(text)) as Map<String, dynamic>;
      return _parseResponse(json);
    } catch (e) {
      throw Exception('レシピの解析に失敗しました: $e\n\nレスポンス: $text');
    }
  }

  String _buildPrompt(String contextText, String sourceTitle) {
    return '''
あなたは料理レシピの専門家です。
以下のテキストから料理レシピの情報を抽出し、指定のJSON形式で返してください。

## 入力テキスト
$contextText

## 出力形式（JSONのみ。余分なテキスト不要）
{
  "title": "料理名（日本語）",
  "description": "料理の簡単な説明（1〜2文）",
  "servings": 2,
  "cookingTime": "30分",
  "ingredients": [
    {
      "group": "グループ名（メイン材料、合わせ調味料など。グループがなければnull）",
      "name": "食材名",
      "amount": "数量（数字のみ、例: 200）",
      "unit": "単位（g, ml, 個, 大さじ, 小さじ など）",
      "note": "補足（薄切り、みじん切りなど。なければnull）"
    }
  ],
  "steps": [
    {
      "order": 1,
      "description": "手順の詳細説明",
      "tip": "コツやポイント（あれば）",
      "durationMinutes": 5
    }
  ],
  "tags": ["和食", "簡単", "時短"]
}

## 注意事項
- レシピ情報が見つからない場合は title を「不明」とし、ingredients と steps を空配列にする
- 分量が不明な場合は amount と unit を null にする
- cookingTime は「○分」「○時間○分」形式
- servings が不明な場合は null
- durationMinutes が不明な場合は null
- すべてのテキストは日本語にする
''';
  }

  String _cleanJson(String text) {
    // マークダウンのコードブロックを除去
    var cleaned = text
        .replaceAll(RegExp(r'```json\s*'), '')
        .replaceAll(RegExp(r'```\s*'), '')
        .trim();

    // JSON部分を抽出
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start >= 0 && end >= 0) {
      cleaned = cleaned.substring(start, end + 1);
    }
    return cleaned;
  }

  ParsedRecipe _parseResponse(Map<String, dynamic> json) {
    final ingredientsJson = (json['ingredients'] as List?) ?? [];
    final stepsJson = (json['steps'] as List?) ?? [];
    final tagsJson = (json['tags'] as List?) ?? [];

    final ingredients = ingredientsJson.map((item) {
      final m = item as Map<String, dynamic>;
      return Ingredient(
        name: m['name']?.toString() ?? '',
        amount: m['amount']?.toString(),
        unit: m['unit']?.toString(),
        note: m['note']?.toString(),
        group: m['group']?.toString(),
      );
    }).where((i) => i.name.isNotEmpty).toList();

    final steps = stepsJson.map((item) {
      final m = item as Map<String, dynamic>;
      return CookingStep(
        order: (m['order'] as num?)?.toInt() ?? 1,
        description: m['description']?.toString() ?? '',
        tip: m['tip']?.toString(),
        durationMinutes: (m['durationMinutes'] as num?)?.toInt(),
      );
    }).where((s) => s.description.isNotEmpty).toList();

    return ParsedRecipe(
      title: json['title']?.toString() ?? '不明なレシピ',
      description: json['description']?.toString(),
      servings: (json['servings'] as num?)?.toInt(),
      cookingTime: json['cookingTime']?.toString(),
      ingredients: ingredients,
      steps: steps,
      tags: tagsJson.map((t) => t.toString()).toList(),
    );
  }
}

class ParsedRecipe {
  final String title;
  final String? description;
  final int? servings;
  final String? cookingTime;
  final List<Ingredient> ingredients;
  final List<CookingStep> steps;
  final List<String> tags;

  ParsedRecipe({
    required this.title,
    this.description,
    this.servings,
    this.cookingTime,
    required this.ingredients,
    required this.steps,
    required this.tags,
  });
}
