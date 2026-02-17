class ConversionResult {
  final bool success;
  final String? outputPath;
  final String? errorMessage;
  final double? compressionRatio;
  final int? originalSize;
  final int? convertedSize;

  ConversionResult({
    required this.success,
    this.outputPath,
    this.errorMessage,
    this.compressionRatio,
    this.originalSize,
    this.convertedSize,
  });

  factory ConversionResult.success({
    required String outputPath,
    int? originalSize,
    int? convertedSize,
  }) {
    return ConversionResult(
      success: true,
      outputPath: outputPath,
      originalSize: originalSize,
      convertedSize: convertedSize,
      compressionRatio: originalSize != null && convertedSize != null
          ? 1 - (convertedSize / originalSize)
          : null,
    );
  }

  factory ConversionResult.failure(String errorMessage) {
    return ConversionResult(
      success: false,
      errorMessage: errorMessage,
    );
  }
}
