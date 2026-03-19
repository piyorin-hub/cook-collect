import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/recipe.dart';
import '../../../../services/database_service.dart';

final databaseServiceProvider =
    Provider<DatabaseService>((ref) => DatabaseService());

class RecipeListState {
  final List<Recipe> recipes;
  final bool isLoading;
  final String searchQuery;

  const RecipeListState({
    this.recipes = const [],
    this.isLoading = false,
    this.searchQuery = '',
  });

  RecipeListState copyWith({
    List<Recipe>? recipes,
    bool? isLoading,
    String? searchQuery,
  }) {
    return RecipeListState(
      recipes: recipes ?? this.recipes,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class RecipeListNotifier extends StateNotifier<RecipeListState> {
  final DatabaseService _db;

  RecipeListNotifier(this._db) : super(const RecipeListState());

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final recipes = await _db.getAllRecipes();
    state = state.copyWith(recipes: recipes, isLoading: false);
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, searchQuery: query);
    final recipes =
        query.isEmpty ? await _db.getAllRecipes() : await _db.searchRecipes(query);
    state = state.copyWith(recipes: recipes, isLoading: false);
  }

  Future<void> save(Recipe recipe) async {
    await _db.saveRecipe(recipe);
    await load();
  }

  Future<void> delete(String id) async {
    await _db.deleteRecipe(id);
    if (state.searchQuery.isEmpty) {
      await load();
    } else {
      await search(state.searchQuery);
    }
  }
}

final recipeListProvider =
    StateNotifierProvider<RecipeListNotifier, RecipeListState>((ref) {
  return RecipeListNotifier(ref.watch(databaseServiceProvider));
});
