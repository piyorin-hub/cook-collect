import 'package:flutter/material.dart';
import '../models/recipe.dart';

class IngredientSection extends StatefulWidget {
  final List<Ingredient> ingredients;

  const IngredientSection({super.key, required this.ingredients});

  @override
  State<IngredientSection> createState() => _IngredientSectionState();
}

class _IngredientSectionState extends State<IngredientSection> {
  final Set<int> _checked = {};

  @override
  Widget build(BuildContext context) {
    if (widget.ingredients.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('材料情報がありません', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    // グループ別に材料を分類
    final groups = <String?, List<Ingredient>>{};
    for (final ingredient in widget.ingredients) {
      final group = ingredient.group;
      groups.putIfAbsent(group, () => []).add(ingredient);
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // チェック済みリセット
          if (_checked.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text('チェックをリセット', style: TextStyle(fontSize: 12)),
                onPressed: () => setState(() => _checked.clear()),
              ),
            ),

          for (final entry in groups.entries) ...[
            if (entry.key != null && entry.key!.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  entry.key!,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            ...entry.value.asMap().entries.map((e) {
              final globalIndex = widget.ingredients.indexOf(e.value);
              return _IngredientTile(
                ingredient: e.value,
                checked: _checked.contains(globalIndex),
                onChanged: (v) {
                  setState(() {
                    if (v == true) {
                      _checked.add(globalIndex);
                    } else {
                      _checked.remove(globalIndex);
                    }
                  });
                },
              );
            }),
            if (entry.key != null && entry.key!.isNotEmpty)
              const Divider(),
          ],
        ],
      ),
    );
  }
}

class _IngredientTile extends StatelessWidget {
  final Ingredient ingredient;
  final bool checked;
  final ValueChanged<bool?> onChanged;

  const _IngredientTile({
    required this.ingredient,
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            // チェックボックス
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: checked
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  width: 2,
                ),
                color: checked
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
              child: checked
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),

            // 食材名
            Expanded(
              child: Text(
                ingredient.name,
                style: TextStyle(
                  decoration: checked ? TextDecoration.lineThrough : null,
                  color: checked ? Colors.grey : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // 分量
            if (ingredient.amount != null || ingredient.unit != null)
              Text(
                [ingredient.amount, ingredient.unit]
                    .where((e) => e != null)
                    .join(''),
                style: TextStyle(
                  color: checked
                      ? Colors.grey
                      : Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: checked ? TextDecoration.lineThrough : null,
                ),
              ),

            // 補足
            if (ingredient.note != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  '(${ingredient.note})',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
