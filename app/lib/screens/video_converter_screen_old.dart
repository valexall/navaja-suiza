import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';

class VideoConverterScreen extends StatefulWidget {
  const VideoConverterScreen({super.key});

  @override
  State<VideoConverterScreen> createState() => _VideoConverterScreenState();
}

class _VideoConverterScreenState extends State<VideoConverterScreen> {
  String? selectedFile;
  String outputFormat = 'MP4';
  String? selectedResolution = '720p';
  bool isProcessing = false;
  String? conversionStatus;
  double conversionProgress = 0.0;

  final List<String> formats = ['MP4', 'WebM', 'AVI', 'MOV', 'MKV', 'FLV'];
  final List<String> resolutions = ['1080p', '720p', '480p', '360p'];
  final List<String> frameRates = ['24 fps', '30 fps', '60 fps'];
  String? selectedFrameRate = '30 fps';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Video Format Converter'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upload Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Video File',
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
                          height: 180,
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
                                Icons.video_library_outlined,
                                size: 48,
                                color: const Color(0xFF059669),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Click to select video file',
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
                            color: const Color(0xFFE6FFED),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF059669)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Color(0xFF059669),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  selectedFile!,
                                  style: GoogleFonts.roboto(
                                    color: const Color(0xFF059669),
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
              const SizedBox(height: 24),
              // Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Output Format
                      Text(
                        'Output Format',
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: formats.map((format) {
                          return ChoiceChip(
                            label: Text(format),
                            selected: outputFormat == format,
                            onSelected: (selected) {
                              setState(() => outputFormat = format);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      // Resolution
                      Text(
                        'Resolution',
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: resolutions.map((res) {
                          return ChoiceChip(
                            label: Text(res),
                            selected: selectedResolution == res,
                            onSelected: (selected) {
                              setState(
                                () => selectedResolution = selected ? res : null,
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      // Frame Rate
                      Text(
                        'Frame Rate',
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: frameRates.map((rate) {
                          return ChoiceChip(
                            label: Text(rate),
                            selected: selectedFrameRate == rate,
                            onSelected: (selected) {
                              setState(
                                () => selectedFrameRate = selected ? rate : null,
                              );
                            },
                          );
                        }).toList(),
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
                    backgroundColor: const Color(0xFF059669),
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
                          'Convert Video',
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
                                color: const Color(0xFF059669),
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
                              Color(0xFF059669),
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
    );
  }

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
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
      Future.delayed(Duration(milliseconds: i * 400), () {
        if (mounted) {
          setState(() => conversionProgress = i / 10);
        }
      });
    }

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          isProcessing = false;
          conversionStatus = 'Conversion completed! File saved to Downloads folder.';
        });
      }
    });
  }
}
