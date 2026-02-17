import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/video_converter_service.dart';
import '../services/file_picker_service.dart';
import '../models/video_conversion_options.dart';

class VideoToMp3Screen extends StatefulWidget {
  const VideoToMp3Screen({super.key});

  @override
  State<VideoToMp3Screen> createState() => _VideoToMp3ScreenState();
}

class _VideoToMp3ScreenState extends State<VideoToMp3Screen> {
  String? selectedFile;
  AudioBitrate selectedBitrate = AudioBitrate.kbps192;
  int currentStep = 0;
  bool isProcessing = false;
  String? resultMessage;
  bool isSuccess = false;

  final _filePickerService = FilePickerService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A1A),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(width: 20),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEC4899),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.music_note_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Video a MP3',
                        style: GoogleFonts.roboto(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Convierte videos a archivos MP3 de alta calidad.',
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Stepper
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              children: [
                _buildStep(1, 'Seleccionar', currentStep >= 0),
                _buildStepLine(currentStep >= 1),
                _buildStep(2, 'Procesar', currentStep >= 1),
                _buildStepLine(currentStep >= 2),
                _buildStep(3, 'Resultado', currentStep >= 2),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  if (currentStep == 0) _buildSelectionStep(),
                  if (currentStep == 1) _buildProcessingStep(),
                  if (currentStep == 2) _buildResultStep(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFEC4899) : const Color(0xFF2A2A2A),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$step',
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : Colors.white30,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 13,
            color: isActive ? const Color(0xFFEC4899) : Colors.white30,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 30, left: 8, right: 8),
        color: isActive ? const Color(0xFFEC4899) : const Color(0xFF2A2A2A),
      ),
    );
  }

  Widget _buildSelectionStep() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selecciona el archivo de video',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2A2A2A), width: 2, style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  Icon(
                    selectedFile == null ? Icons.cloud_upload_outlined : Icons.check_circle,
                    size: 48,
                    color: selectedFile == null ? Colors.white30 : const Color(0xFFEC4899),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    selectedFile == null 
                        ? 'Haz clic para seleccionar un archivo'
                        : 'Archivo seleccionado',
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (selectedFile != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      selectedFile!.split('\\').last,
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: Colors.white54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              const Icon(Icons.tune, color: Colors.white60, size: 20),
              const SizedBox(width: 8),
              Text(
                'OPCIONES DE CONFIGURACIÓN',
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white60,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Calidad de Audio (Bitrate)',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AudioBitrate.values.map((bitrate) {
              final isSelected = selectedBitrate == bitrate;
              return InkWell(
                onTap: () => setState(() => selectedBitrate = bitrate),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEC4899) : const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    bitrate.displayName,
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.white60,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: selectedFile == null ? null : () {
                setState(() {
                  currentStep = 1;
                  isProcessing = true;
                });
                _handleConvert();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEC4899),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Convertir',
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingStep() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEC4899)),
              strokeWidth: 4,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Convirtiendo a MP3...',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Por favor espera mientras procesamos tu archivo',
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultStep() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFEC4899).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Color(0xFFEC4899),
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '¡Conversión completada!',
            style: GoogleFonts.roboto(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tu archivo MP3 ha sido creado exitosamente',
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: Colors.white60,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    currentStep = 0;
                    selectedFile = null;
                    isProcessing = false;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF2A2A2A)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: Text(
                  'Nueva conversión',
                  style: GoogleFonts.roboto(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEC4899),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: Text(
                  'Abrir archivo',
                  style: GoogleFonts.roboto(fontWeight: FontWeight.w600),
                ),
              ),
            ],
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
    
    final options = AudioConversionOptions(
      inputPath: selectedFile!,
      bitrate: selectedBitrate,
    );

    final result = await converterService.convertToMp3(options: options);

    setState(() {
      currentStep = 2;
      isProcessing = false;
      isSuccess = result.success;
      if (result.success) {
        resultMessage = 'Conversión completada! Archivo MP3 guardado en ${result.outputPath}';
      } else {
        resultMessage = result.errorMessage ?? 'La conversión falló';
      }
    });
  }
}
