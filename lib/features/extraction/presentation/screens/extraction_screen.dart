import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/url_validator.dart';
import '../../../../models/recipe.dart';
import '../../../recipe_list/presentation/providers/recipe_list_provider.dart';
import '../providers/extraction_provider.dart';
import '../widgets/recipe_result_card.dart';

class ExtractionScreen extends ConsumerStatefulWidget {
  const ExtractionScreen({super.key});

  @override
  ConsumerState<ExtractionScreen> createState() => _ExtractionScreenState();
}

class _ExtractionScreenState extends ConsumerState<ExtractionScreen> {
  final _controller = TextEditingController();
  final _uuid = const Uuid();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _extract() {
    final url = _controller.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URLを入力してください')),
      );
      return;
    }
    if (!UrlValidator.isValid(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('有効なURLを入力してください')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(extractionProvider.notifier).extract(url);
  }

  Future<void> _save(Recipe recipe) async {
    final saved = recipe.copyWith(
      id: _uuid.v4(),
      savedAt: DateTime.now(),
    );
    await ref.read(recipeListProvider.notifier).save(saved);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('レシピを保存しました')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // URL input card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'URLを貼り付けてレシピを抽出',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'YouTubeや各種レシピサイトのURLを入力すると、材料・手順を自動でまとめます',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'https://www.youtube.com/watch?v=…',
                        ),
                        keyboardType: TextInputType.url,
                        onSubmitted: (_) => _extract(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: state.status == ExtractionStatus.loading
                          ? null
                          : _extract,
                      child: const Text('抽出する'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Text(
                      '対応ソース：',
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey[400]),
                    ),
                    _SourceChip(
                        label: '▶ YouTube',
                        color: Colors.red.shade50,
                        textColor: Colors.red),
                    _SourceChip(
                        label: 'クックパッド',
                        color: Colors.orange.shade50,
                        textColor: Colors.orange.shade700),
                    _SourceChip(
                        label: 'DELISH KITCHEN',
                        color: Colors.orange.shade50,
                        textColor: Colors.orange.shade700),
                    _SourceChip(
                        label: 'Nadia',
                        color: Colors.orange.shade50,
                        textColor: Colors.orange.shade700),
                    _SourceChip(
                        label: 'その他レシピサイト',
                        color: Colors.orange.shade50,
                        textColor: Colors.orange.shade700),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Loading
        if (state.status == ExtractionStatus.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFFF97316)),
                  SizedBox(height: 16),
                  Text(
                    'レシピを解析中...',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

        // Error
        if (state.status == ExtractionStatus.error)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'エラーが発生しました',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.error ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Result
        if (state.status == ExtractionStatus.success && state.recipe != null)
          RecipeResultCard(
            recipe: state.recipe!,
            onSave: () => _save(state.recipe!),
          ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _SourceChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: textColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}
