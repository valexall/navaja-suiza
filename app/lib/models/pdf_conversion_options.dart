enum ConversionDirection {
  pdfToWord,
  wordToPdf;

  String get displayName {
    switch (this) {
      case ConversionDirection.pdfToWord:
        return 'PDF to Word';
      case ConversionDirection.wordToPdf:
        return 'Word to PDF';
    }
  }

  String get sourceFormat {
    switch (this) {
      case ConversionDirection.pdfToWord:
        return 'PDF';
      case ConversionDirection.wordToPdf:
        return 'Word';
    }
  }

  String get targetFormat {
    switch (this) {
      case ConversionDirection.pdfToWord:
        return 'Word';
      case ConversionDirection.wordToPdf:
        return 'PDF';
    }
  }
}

class PdfConversionOptions {
  final String inputPath;
  final ConversionDirection direction;

  PdfConversionOptions({
    required this.inputPath,
    required this.direction,
  });
}
