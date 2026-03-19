import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/recipe.dart';
import '../providers/recipe_list_provider.dart';

class RecipeListScreen extends ConsumerStatefulWidget {
  const RecipeListScreen({super.key});

  @override
  ConsumerState<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends ConsumerState<RecipeListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(recipeListProvider.notifier).load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recipeListProvider);

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'レシピを検索...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(recipeListProvider.notifier).search('');
                      },
                    )
                  : null,
            ),
            onChanged: (q) {
              ref.read(recipeListProvider.notifier).search(q);
              setState(() {});
            },
          ),
        ),

        // Content
        Expanded(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.recipes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bookmark_outline,
                              size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            state.searchQuery.isNotEmpty
                                ? '検索結果がありません'
                                : '保存されたレシピはまだありません',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          if (state.searchQuery.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'URLからレシピを抽出して保存しましょう',
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey[400]),
                              ),
                            ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: state.recipes.length,
                      itemBuilder: (context, i) {
                        final recipe = state.recipes[i];
                        return _RecipeListTile(
                          recipe: recipe,
                          onTap: () => context.push('/recipe/${recipe.id}'),
                          onDelete: () => _confirmDelete(recipe),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _confirmDelete(Recipe recipe) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('レシピを削除'),
        content: Text('「${recipe.title}」を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(recipeListProvider.notifier).delete(recipe.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );
  }
}

class _RecipeListTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RecipeListTile({
    required this.recipe,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Source type icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: recipe.sourceType == 'YouTube'
                      ? Colors.red.shade50
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  recipe.sourceType == 'YouTube'
                      ? Icons.play_circle
                      : Icons.language,
                  color: recipe.sourceType == 'YouTube'
                      ? Colors.red
                      : Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              // Title + meta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (recipe.time.isNotEmpty)
                          Text(
                            '⏱ ${recipe.time}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500]),
                          ),
                        if (recipe.time.isNotEmpty &&
                            recipe.ingredients.isNotEmpty)
                          Text('  ·  ',
                              style: TextStyle(color: Colors.grey[400])),
                        if (recipe.ingredients.isNotEmpty)
                          Text(
                            '${recipe.ingredients.length}品目',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500]),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Delete button
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.grey[400]),
                onPressed: onDelete,
                tooltip: '削除',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
