enum DownloadFormat {
  mp4,
  webm,
  flv,
  avi;

  String get displayName => name.toUpperCase();
}

class DownloadOptions {
  final String url;
  final VideoQuality quality;
  final DownloadFormat format;

  DownloadOptions({
    required this.url,
    required this.quality,
    required this.format,
  });
}

enum VideoQuality {
  p240('240p'),
  p360('360p'),
  p480('480p'),
  p720('720p'),
  p1080('1080p');

  final String displayName;
  const VideoQuality(this.displayName);
}
