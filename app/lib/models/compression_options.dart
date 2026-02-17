enum CompressionLevel {
  low,
  medium,
  high;

  String get displayName {
    switch (this) {
      case CompressionLevel.low:
        return 'Low (Fast, Larger File)';
      case CompressionLevel.medium:
        return 'Medium (Balanced)';
      case CompressionLevel.high:
        return 'High (Slow, Smaller File)';
    }
  }

  String get description {
    switch (this) {
      case CompressionLevel.low:
        return 'Quick compression with minimal quality loss (~20% size reduction)';
      case CompressionLevel.medium:
        return 'Balanced compression with good quality (~40% size reduction)';
      case CompressionLevel.high:
        return 'Maximum compression with slight quality loss (~60% size reduction)';
    }
  }

  double get compressionRatio {
    switch (this) {
      case CompressionLevel.low:
        return 0.2;
      case CompressionLevel.medium:
        return 0.4;
      case CompressionLevel.high:
        return 0.6;
    }
  }
}

class CompressionOptions {
  final CompressionLevel level;
  final List<String> filePaths;

  CompressionOptions({
    required this.level,
    required this.filePaths,
  });
}
