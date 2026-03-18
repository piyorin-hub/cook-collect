import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../services/url_detector.dart';

class AddRecipeScreen extends StatefulWidget {
  /// 他アプリから共有されたURL（省略可）
  final String? initialUrl;

  const AddRecipeScreen({super.key, this.initialUrl});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _urlController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialUrl != null) {
      // 共有URLが渡された場合はそちらを優先
      _urlController.text = widget.initialUrl!;
    } else {
      _tryPasteFromClipboard();
    }
  }

  Future<void> _tryPasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (UrlDetector.isValidUrl(text)) {
      _urlController.text = text;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _extractRecipe() async {
    final url = _urlController.text.trim();
    if (!UrlDetector.isValidUrl(url)) {
      setState(() => _errorMessage = '有効なURLを入力してください');
      return;
    }

    if (repository.geminiApiKey == null || repository.geminiApiKey!.isEmpty) {
      setState(() => _errorMessage = 'Gemini APIキーが未設定です。設定画面から入力してください。');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = 'URLを解析中...';
    });

    try {
      final sourceType = UrlDetector.detect(url);

      setState(() {
        _statusMessage = sourceType.name == 'youtube'
            ? 'YouTube動画情報を取得中...'
            : 'ページコンテンツを取得中...';
      });

      // ステータスを段階的に更新（擬似的）
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _statusMessage = 'AIがレシピを解析中... (最大20秒)');

      await repository.extractAndSave(url);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('レシピを追加しました！'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('レシピを追加'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ソース対応アイコン
            _SourceIcons(),
            const SizedBox(height: 24),

            Text(
              'URLを入力',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // URL入力フィールド
            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              autofocus: true,
              enabled: !_isLoading,
              decoration: InputDecoration(
                hintText: 'https://...',
                prefixIcon: const Icon(Icons.link),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.content_paste),
                  tooltip: 'クリップボードから貼り付け',
                  onPressed: _isLoading
                      ? null
                      : () async {
                          final data = await Clipboard.getData(Clipboard.kTextPlain);
                          if (data?.text != null) {
                            _urlController.text = data!.text!;
                          }
                        },
                ),
              ),
              onSubmitted: (_) => _extractRecipe(),
            ),
            const SizedBox(height: 8),

            // エラーメッセージ
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: colorScheme.onErrorContainer),
                ),
              ),

            const SizedBox(height: 24),

            // 実行ボタン
            if (_isLoading)
              Column(
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              )
            else
              FilledButton.icon(
                onPressed: _extractRecipe,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('レシピを抽出'),
              ),

            const SizedBox(height: 16),

            // ヒント
            Text(
              'AIがページ・動画からレシピを自動的に抽出します。\nYouTubeは字幕がある動画のほうが精度が高まります。',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceIcons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sources = [
      ('YouTube', Icons.play_circle_filled, Colors.red),
      ('レシピサイト', Icons.language, Colors.blue),
      ('X / Twitter', Icons.tag, Colors.black87),
      ('Instagram', Icons.photo_camera, Colors.purple),
      ('TikTok', Icons.music_note, Colors.teal),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '対応ソース',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: sources.map((s) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(s.$2, size: 16, color: s.$3),
                  const SizedBox(width: 4),
                  Text(s.$1, style: const TextStyle(fontSize: 12)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
