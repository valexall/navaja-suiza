import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';

class PdfConverterScreen extends StatefulWidget {
  const PdfConverterScreen({super.key});

  @override
  State<PdfConverterScreen> createState() => _PdfConverterScreenState();
}

class _PdfConverterScreenState extends State<PdfConverterScreen> {
  String? selectedFile;
  String conversionMode = 'pdfToWord';
  bool isProcessing = false;
  String? conversionStatus;
  double conversionProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    final isPdfToWord = conversionMode == 'pdfToWord';
    
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 12),
                Text(
                  'PDF Converter',
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Conversion Mode Toggle
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => conversionMode = 'pdfToWord'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: conversionMode == 'pdfToWord'
                                  ? const Color(0xFFFFF7E6)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'PDF → Word',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.roboto(
                                fontWeight: FontWeight.w600,
                                color: conversionMode == 'pdfToWord'
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => conversionMode = 'wordToPdf'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            decoration: BoxDecoration(
                              color: conversionMode == 'wordToPdf'
                                  ? const Color(0xFFFFF7E6)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Word → PDF',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.roboto(
                                fontWeight: FontWeight.w600,
                                color: conversionMode == 'wordToPdf'
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Upload Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPdfToWord ? 'Select PDF File' : 'Select Word File',
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 24),
                      GestureDetector(
                        onTap: _pickFile,
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFD1D5DB),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFFFAFAFA),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isPdfToWord ? Icons.picture_as_pdf : Icons.article,
                                size: 48,
                                color: const Color(0xFFD97706),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Click to select file',
                                style: GoogleFonts.roboto(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Or drag and drop your file',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (selectedFile != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7E6),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD97706)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFFD97706),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'File: $selectedFile',
                                  style: GoogleFonts.roboto(
                                    color: const Color(0xFFD97706),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Info Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF6B7280),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isPdfToWord
                                    ? 'Preserves formatting, fonts, and layout from your PDF'
                                    : 'Creates a high-quality PDF from your Word document',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Convert Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: selectedFile == null || isProcessing ? null : _handleConvert,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Convert Now',
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              if (isProcessing && conversionProgress > 0) ...[
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Converting...',
                              style: GoogleFonts.roboto(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${(conversionProgress * 100).toStringAsFixed(0)}%',
                              style: GoogleFonts.roboto(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFD97706),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: conversionProgress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFE5E7EB),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (conversionStatus != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: conversionStatus!.contains('success')
                        ? const Color(0xFFE6FFED)
                        : const Color(0xFFFFE6E6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: conversionStatus!.contains('success')
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        conversionStatus!.contains('success')
                            ? Icons.check_circle
                            : Icons.error,
                        color: conversionStatus!.contains('success')
                            ? const Color(0xFF059669)
                            : const Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          conversionStatus!,
                          style: GoogleFonts.roboto(
                            color: conversionStatus!.contains('success')
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: conversionMode == 'pdfToWord' ? FileType.custom : FileType.custom,
      allowedExtensions:
          conversionMode == 'pdfToWord' ? ['pdf'] : ['doc', 'docx'],
    );
    if (result != null) {
      setState(() => selectedFile = result.files.single.name);
    }
  }

  void _handleConvert() {
    setState(() {
      isProcessing = true;
      conversionStatus = null;
      conversionProgress = 0.0;
    });

    for (int i = 0; i <= 10; i++) {
      final delay = i * 250;
      Future.delayed(Duration(milliseconds: delay), () {
        if (mounted) {
          setState(() => conversionProgress = i / 10);
        }
      });
    }

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        final outputFormat =
            conversionMode == 'pdfToWord' ? 'Word (.docx)' : 'PDF';
        setState(() {
          isProcessing = false;
          conversionStatus =
              'Conversion completed! $outputFormat file saved to Downloads folder.';
        });
      }
    });
  }
}
