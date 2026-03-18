import 'package:youtube_explode_dart/youtube_explode_dart.dart';

/// YouTubeから動画情報・概要欄・字幕を取得するサービス
class YoutubeExtractor {
  static Future<YoutubeContent> extract(String url) async {
    final yt = YoutubeExplode();
    try {
      final video = await yt.videos.get(url);

      // 概要欄テキスト
      final description = video.description;

      // 字幕を試みる（日本語 → 英語 → 自動生成の順）
      String? transcriptText;
      try {
        final trackManifest = await yt.videos.closedCaptions.getManifest(video.id);
        final tracks = trackManifest.tracks;

        // 日本語字幕を優先
        final jaTrack = tracks.where((t) => t.language.code == 'ja').firstOrNull
            ?? tracks.where((t) => t.language.code.startsWith('ja')).firstOrNull
            ?? tracks.firstOrNull;

        if (jaTrack != null) {
          final captions = await yt.videos.closedCaptions.get(jaTrack);
          transcriptText = captions.captions
              .map((c) => c.text)
              .join(' ')
              .replaceAll(RegExp(r'\[.*?\]'), '') // [音楽] などを除去
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
        }
      } catch (_) {
        // 字幕なし - 概要欄のみ使用
      }

      return YoutubeContent(
        title: video.title,
        description: description,
        transcript: transcriptText,
        thumbnailUrl: video.thumbnails.highResUrl,
        channelName: video.author,
        duration: video.duration,
        videoId: video.id.value,
      );
    } finally {
      yt.close();
    }
  }

  /// 概要欄と字幕を結合してGemini用テキストを生成
  static String buildContextText(YoutubeContent content) {
    final buffer = StringBuffer();
    buffer.writeln('【動画タイトル】${content.title}');
    buffer.writeln('【チャンネル】${content.channelName}');
    if (content.duration != null) {
      buffer.writeln('【動画時間】${_formatDuration(content.duration!)}');
    }
    buffer.writeln();

    buffer.writeln('【概要欄】');
    buffer.writeln(content.description.isEmpty ? '(概要欄なし)' : content.description);

    if (content.transcript != null && content.transcript!.isNotEmpty) {
      buffer.writeln();
      buffer.writeln('【字幕テキスト】');
      // 字幕は長くなる可能性があるため最初の4000文字に制限
      final transcript = content.transcript!;
      buffer.writeln(
        transcript.length > 4000
            ? '${transcript.substring(0, 4000)}...(以下略)'
            : transcript,
      );
    }

    return buffer.toString();
  }

  static String _formatDuration(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    final s = duration.inSeconds.remainder(60);
    if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class YoutubeContent {
  final String title;
  final String description;
  final String? transcript;
  final String thumbnailUrl;
  final String channelName;
  final Duration? duration;
  final String videoId;

  YoutubeContent({
    required this.title,
    required this.description,
    this.transcript,
    required this.thumbnailUrl,
    required this.channelName,
    this.duration,
    required this.videoId,
  });
}
