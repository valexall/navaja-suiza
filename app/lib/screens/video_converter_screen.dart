import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/video_converter_service.dart';
import '../services/file_picker_service.dart';
import '../models/video_conversion_options.dart';

class VideoConverterScreen extends StatefulWidget {
  const VideoConverterScreen({super.key});

  @override
  State<VideoConverterScreen> createState() => _VideoConverterScreenState();
}

class _VideoConverterScreenState extends State<VideoConverterScreen> {
  String? selectedFile;
  VideoFormat outputFormat = VideoFormat.mp4;
  VideoQuality? selectedQuality = VideoQuality.p720;
  String? resultMessage;
  bool isSuccess = false;

  final _filePickerService = FilePickerService();

  @override
  Widget build(BuildContext context) {
    final converterService = context.watch<VideoConverterService>();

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
                  'Video Format Converter',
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
                        onTap: converterService.isProcessing ? null : _pickFile,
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
                              const Icon(Icons.check_circle, color: Color(0xFF059669)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'File: ${selectedFile!.split('/').last}',
                                  style: GoogleFonts.roboto(color: const Color(0xFF059669)),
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
              // Format Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Output Format',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: VideoFormat.values.map((format) {
                          return ChoiceChip(
                            label: Text(format.displayName),
                            selected: outputFormat == format,
                            onSelected: converterService.isProcessing
                                ? null
                                : (selected) {
                                    setState(() => outputFormat = format);
                                  },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Quality',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: VideoQuality.values.map((quality) {
                          return ChoiceChip(
                            label: Text(quality.displayName),
                            selected: selectedQuality == quality,
                            onSelected: converterService.isProcessing
                                ? null
                                : (selected) {
                                    setState(() => selectedQuality = quality);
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
                  onPressed: selectedFile == null || converterService.isProcessing
                      ? null
                      : _handleConvert,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: converterService.isProcessing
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
              if (converterService.isProcessing && converterService.progress > 0) ...[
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
                              converterService.statusMessage ?? 'Converting...',
                              style: GoogleFonts.roboto(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${(converterService.progress * 100).toStringAsFixed(0)}%',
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
                            value: converterService.progress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFE5E7EB),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF059669)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (resultMessage != null) ...[
                const SizedBox(height: 16),
                _buildResultMessage(),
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

  Widget _buildResultMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSuccess ? const Color(0xFFE6FFED) : const Color(0xFFFFE6E6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSuccess ? const Color(0xFF059669) : const Color(0xFFDC2626),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle : Icons.error,
            color: isSuccess ? const Color(0xFF059669) : const Color(0xFFDC2626),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              resultMessage!,
              style: GoogleFonts.roboto(
                color: isSuccess ? const Color(0xFF059669) : const Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    final filePath = await _filePickerService.pickVideoFile();
    if (filePath != null) {
      setState(() {
        selectedFile = filePath;
        resultMessage = null;
      });
    }
  }

  Future<void> _handleConvert() async {
    if (selectedFile == null) return;

    final converterService = context.read<VideoConverterService>();
    
    final options = VideoConversionOptions(
      inputPath: selectedFile!,
      outputFormat: outputFormat,
      quality: selectedQuality,
    );

    final result = await converterService.convertVideo(options: options);

    setState(() {
      isSuccess = result.success;
      resultMessage = result.success
          ? 'Video converted successfully to ${outputFormat.displayName}!'
          : result.errorMessage ?? 'Conversion failed';
    });
  }
}
