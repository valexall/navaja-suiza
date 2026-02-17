import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/conversion_result.dart';
import '../models/pdf_conversion_options.dart';

class PdfConverterService extends ChangeNotifier {
  bool _isProcessing = false;
  double _progress = 0.0;
  String? _statusMessage;

  bool get isProcessing => _isProcessing;
  double get progress => _progress;
  String? get statusMessage => _statusMessage;

  /// Convert PDF to Word or Word to PDF
  Future<ConversionResult> convert({
    required PdfConversionOptions options,
    Function(double)? onProgress,
  }) async {
    try {
      _setProcessing(true, 'Starting ${options.direction.displayName} conversion...');

      for (int i = 0; i <= 100; i += 20) {
        await Future.delayed(const Duration(milliseconds: 300));
        _updateProgress(i / 100, 'Converting... $i%');
        onProgress?.call(i / 100);
      }

      // TODO: Implement actual PDF conversion
      // For PDF to Word: Use pdf package + docx generation
      // For Word to PDF: Use printing package or external library

      final extension = options.direction == ConversionDirection.pdfToWord
          ? 'docx'
          : 'pdf';
      
      final outputPath = options.inputPath.replaceAll(
        RegExp(r'\.[^.]+$'),
        '.$extension',
      );

      _setProcessing(false, 'Conversion completed!');
      
      return ConversionResult.success(
        outputPath: outputPath,
        originalSize: 5000000,
        convertedSize: 4500000,
      );
    } catch (e) {
      _setProcessing(false, null);
      return ConversionResult.failure('PDF conversion failed: ${e.toString()}');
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
