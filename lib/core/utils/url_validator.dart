class UrlValidator {
  static bool isValid(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool isYoutube(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }
}
