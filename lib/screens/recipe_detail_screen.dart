import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../models/recipe.dart';
import '../widgets/ingredient_section.dart';
import '../widgets/steps_section.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Recipe _recipe;
  int _activeTab = 0; // 0: 材料, 1: 手順

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ヘッダー（サムネイル + タイトル）
          SliverAppBar(
            expandedHeight: _recipe.thumbnailUrl != null ? 240 : 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _recipe.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: _recipe.thumbnailUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _recipe.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _PlaceholderBg(),
                        ),
                        // グラデーション
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black54],
                            ),
                          ),
                        ),
                      ],
                    )
                  : _PlaceholderBg(),
            ),
            actions: [
              // お気に入りボタン
              IconButton(
                icon: Icon(
                  _recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _recipe.isFavorite ? Colors.red : null,
                ),
                onPressed: () async {
                  await repository.toggleFavorite(_recipe);
                  setState(() {});
                },
              ),
              // ソースを開く
              IconButton(
                icon: const Icon(Icons.open_in_new),
                tooltip: '元のページを開く',
                onPressed: () => _openSource(),
              ),
            ],
          ),

          // メタ情報
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ソースタイプ + 保存日
                  Row(
                    children: [
                      _SourceBadge(sourceType: _recipe.sourceType),
                      const Spacer(),
                      Text(
                        _formatDate(_recipe.savedAt),
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),

                  if (_recipe.description != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _recipe.description!,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // 分量・調理時間
                  Wrap(
                    spacing: 12,
                    children: [
                      if (_recipe.servings != null)
                        _InfoChip(
                          icon: Icons.people_outline,
                          label: '${_recipe.servings}人分',
                        ),
                      if (_recipe.cookingTime != null)
                        _InfoChip(
                          icon: Icons.timer_outlined,
                          label: _recipe.cookingTime!,
                        ),
                    ],
                  ),

                  if (_recipe.tags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _recipe.tags
                          .map((tag) => Chip(
                                label: Text(tag),
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ))
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // タブ（材料 / 手順）
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabHeaderDelegate(
              activeTab: _activeTab,
              ingredientCount: _recipe.ingredients.length,
              stepCount: _recipe.steps.length,
              onTabChanged: (idx) => setState(() => _activeTab = idx),
            ),
          ),

          // コンテンツ
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _activeTab == 0
                  ? IngredientSection(
                      key: const ValueKey('ingredients'),
                      ingredients: _recipe.ingredients,
                    )
                  : StepsSection(
                      key: const ValueKey('steps'),
                      steps: _recipe.steps,
                    ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Future<void> _openSource() async {
    final uri = Uri.tryParse(_recipe.sourceUrl);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
  }
}

class _PlaceholderBg extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.restaurant,
        size: 64,
        color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  final SourceType sourceType;

  const _SourceBadge({required this.sourceType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${sourceType.icon} ${sourceType.label}',
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final int activeTab;
  final int ingredientCount;
  final int stepCount;
  final ValueChanged<int> onTabChanged;

  _TabHeaderDelegate({
    required this.activeTab,
    required this.ingredientCount,
    required this.stepCount,
    required this.onTabChanged,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: '材料 ($ingredientCount)',
              icon: Icons.shopping_basket_outlined,
              selected: activeTab == 0,
              onTap: () => onTabChanged(0),
            ),
          ),
          Expanded(
            child: _Tab(
              label: '手順 ($stepCount)',
              icon: Icons.format_list_numbered,
              selected: activeTab == 1,
              onTap: () => onTabChanged(1),
            ),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 48;

  @override
  double get minExtent => 48;

  @override
  bool shouldRebuild(_TabHeaderDelegate old) =>
      activeTab != old.activeTab ||
      ingredientCount != old.ingredientCount ||
      stepCount != old.stepCount;
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? colorScheme.primary : Colors.grey.shade300,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? colorScheme.primary : Colors.grey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected ? colorScheme.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
