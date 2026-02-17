enum VideoFormat {
  mp4,
  webm,
  avi,
  mov,
  mkv,
  flv;

  String get extension => name;
  
  String get displayName => name.toUpperCase();
}

enum AudioBitrate {
  kbps128('128 kbps'),
  kbps192('192 kbps'),
  kbps256('256 kbps'),
  kbps320('320 kbps');

  final String displayName;
  const AudioBitrate(this.displayName);

  int get value {
    switch (this) {
      case AudioBitrate.kbps128:
        return 128;
      case AudioBitrate.kbps192:
        return 192;
      case AudioBitrate.kbps256:
        return 256;
      case AudioBitrate.kbps320:
        return 320;
    }
  }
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

class VideoConversionOptions {
  final String inputPath;
  final VideoFormat outputFormat;
  final VideoQuality? quality;

  VideoConversionOptions({
    required this.inputPath,
    required this.outputFormat,
    this.quality,
  });
}

class AudioConversionOptions {
  final String inputPath;
  final AudioBitrate bitrate;

  AudioConversionOptions({
    required this.inputPath,
    required this.bitrate,
  });
}
