import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/recipe.dart';
import 'gemini_service.dart';
import 'url_detector.dart';
import 'web_extractor.dart';
import 'youtube_extractor.dart';

/// レシピの抽出・保存・取得を管理するリポジトリ
class RecipeRepository {
  static const _boxName = 'recipes';
  static const _settingsBoxName = 'settings';
  static const _apiKeyName = 'gemini_api_key';

  late Box<Recipe> _box;
  late Box<dynamic> _settings;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(RecipeAdapter());
    Hive.registerAdapter(IngredientAdapter());
    Hive.registerAdapter(CookingStepAdapter());
    Hive.registerAdapter(SourceTypeAdapter());

    _box = await Hive.openBox<Recipe>(_boxName);
    _settings = await Hive.openBox(_settingsBoxName);
  }

  // ========== API Key ==========

  String? get geminiApiKey => _settings.get(_apiKeyName) as String?;

  Future<void> saveApiKey(String key) async {
    await _settings.put(_apiKeyName, key);
  }

  // ========== レシピ抽出 ==========

  /// URLからレシピを抽出して保存する
  Future<Recipe> extractAndSave(String url) async {
    final apiKey = geminiApiKey;
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini APIキーが設定されていません。\n設定画面からAPIキーを入力してください。');
    }

    final sourceType = UrlDetector.detect(url);
    final gemini = GeminiService(apiKey);

    String contextText;
    String? thumbnailUrl;
    String sourceTitle;

    if (sourceType == SourceType.youtube) {
      // YouTube
      final content = await YoutubeExtractor.extract(url);
      contextText = YoutubeExtractor.buildContextText(content);
      thumbnailUrl = content.thumbnailUrl;
      sourceTitle = content.title;
    } else {
      // Webサイト・その他
      final content = await WebExtractor.extract(url);
      contextText = '【タイトル】${content.title}\n\n${content.rawText}';
      thumbnailUrl = content.thumbnailUrl;
      sourceTitle = content.title;
    }

    // Geminiでレシピ解析
    final parsed = await gemini.parseRecipe(contextText, sourceTitle);

    // Recipeオブジェクト作成
    final recipe = Recipe(
      id: const Uuid().v4(),
      title: parsed.title,
      description: parsed.description,
      sourceUrl: url,
      sourceType: sourceType,
      ingredients: parsed.ingredients,
      steps: parsed.steps,
      thumbnailUrl: thumbnailUrl,
      savedAt: DateTime.now(),
      servings: parsed.servings,
      cookingTime: parsed.cookingTime,
      tags: parsed.tags,
    );

    await _box.put(recipe.id, recipe);
    return recipe;
  }

  // ========== CRUD ==========

  List<Recipe> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  List<Recipe> getFavorites() {
    return _box.values.where((r) => r.isFavorite).toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  List<Recipe> search(String query) {
    final q = query.toLowerCase();
    return _box.values.where((r) {
      return r.title.toLowerCase().contains(q) ||
          (r.description?.toLowerCase().contains(q) ?? false) ||
          r.tags.any((t) => t.toLowerCase().contains(q)) ||
          r.ingredients.any((i) => i.name.toLowerCase().contains(q));
    }).toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    recipe.isFavorite = !recipe.isFavorite;
    await recipe.save();
  }

  Future<void> delete(Recipe recipe) async {
    await recipe.delete();
  }

  Future<void> update(Recipe recipe) async {
    await recipe.save();
  }
}
