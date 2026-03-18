import '../models/recipe.dart';

/// URLからソースタイプを判定するサービス
class UrlDetector {
  static SourceType detect(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return SourceType.other;

    final host = uri.host.toLowerCase();

    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      return SourceType.youtube;
    }
    if (host.contains('twitter.com') || host.contains('x.com')) {
      return SourceType.twitter;
    }
    if (host.contains('instagram.com')) {
      return SourceType.instagram;
    }
    if (host.contains('tiktok.com')) {
      return SourceType.tiktok;
    }
    return SourceType.website;
  }

  /// YouTubeのビデオIDを抽出
  static String? extractYoutubeVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    // youtu.be/VIDEO_ID
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }

    // youtube.com/watch?v=VIDEO_ID
    if (uri.host.contains('youtube.com')) {
      if (uri.queryParameters.containsKey('v')) {
        return uri.queryParameters['v'];
      }
      // youtube.com/shorts/VIDEO_ID
      if (uri.pathSegments.contains('shorts') && uri.pathSegments.length > 1) {
        final idx = uri.pathSegments.indexOf('shorts');
        return uri.pathSegments[idx + 1];
      }
    }
    return null;
  }

  static bool isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}
