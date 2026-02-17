import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/conversion_result.dart';
import '../models/compression_options.dart';

class FileCompressorService extends ChangeNotifier {
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _statusMessage;

  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  String? get statusMessage => _statusMessage;

  /// Compress files with specified compression level
  Future<ConversionResult> compress({
    required CompressionOptions options,
    Function(double)? onProgress,
  }) async {
    try {
      _setProcessing(true, 'Compressing ${options.filePaths.length} file(s)...');

      int totalFiles = options.filePaths.length;
      int originalTotalSize = 0;
      int compressedTotalSize = 0;

      for (int i = 0; i < totalFiles; i++) {
        final progress = (i + 1) / totalFiles;
        _updateProgress(
          progress,
          'Compressing file ${i + 1} of $totalFiles...',
        );
        onProgress?.call(progress);

        // Simulate compression
        await Future.delayed(const Duration(milliseconds: 500));

        // Mock size calculation
        const mockFileSize = 5000000;
        originalTotalSize += mockFileSize;
        compressedTotalSize += (mockFileSize * (1 - options.level.compressionRatio)).toInt();
      }

      // TODO: Implement actual compression
      // For images: Use image package
      // For videos: Use FFmpeg with compression settings
      // For documents: Use zip compression

      _setProcessing(false, 'Compression completed!');
      
      return ConversionResult.success(
        outputPath: 'compressed_files',
        originalSize: originalTotalSize,
        convertedSize: compressedTotalSize,
      );
    } catch (e) {
      _setProcessing(false, null);
      return ConversionResult.failure('Compression failed: ${e.toString()}');
    }
  }

  void _setProcessing(bool value, String? message) {
    _isProcessing = value;
    _statusMessage = message;
    _progress = value ? 0.0 : 1.0;
    notifyListeners();
  }

  void _updateProgress(double value, String message) {
    _progress = value;
    _statusMessage = message;
    notifyListeners();
  }

  void reset() {
    _isProcessing = false;
    _progress = 0.0;
    _statusMessage = null;
    notifyListeners();
  }
}
