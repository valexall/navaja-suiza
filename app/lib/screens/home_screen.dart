import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'category_screen.dart';
import 'video_downloader_screen.dart';
import 'video_to_mp3_screen.dart';
import 'youtube_mp3_downloader_screen.dart';
import 'video_converter_screen.dart';
import 'pdf_converter_screen.dart';
import 'file_compressor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Logo Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF2A2A2A)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'NAVAJA SUIZA DIGITAL',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Title
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Tool',
                          style: GoogleFonts.roboto(
                            fontSize: 72,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                        TextSpan(
                          text: 'Box',
                          style: GoogleFonts.roboto(
                            fontSize: 72,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFEF4444),
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Red line
                  Container(
                    width: 80,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Subtitle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'La navaja suiza digital. Todas las herramientas que necesitas para\nconvertir, descargar y comprimir tus archivos, en un solo lugar.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        color: Colors.white60,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                  // Cards Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 80),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildCategoryCard(
                            context: context,
                            icon: Icons.download_rounded,
                            title: 'Descargas',
                            description: 'Descarga videos y música de tus\nplataformas favoritas',
                            toolCount: 3,
                            tools: [
                              ToolInfo('Video Downloader', const VideoDownloaderScreen()),
                              ToolInfo('Video to MP3', const VideoToMp3Screen()),
                              ToolInfo('YouTube MP3 Downloader', const YoutubeMp3DownloaderScreen()),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildCategoryCard(
                            context: context,
                            icon: Icons.sync_rounded,
                            title: 'Conversión',
                            description: 'Convierte archivos entre diferentes\nformatos fácilmente',
                            toolCount: 4,
                            tools: [
                              ToolInfo('Video Converter', const VideoConverterScreen()),
                              ToolInfo('PDF Converter', const PdfConverterScreen()),
                              ToolInfo('Video to MP3', const VideoToMp3Screen()),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildCategoryCard(
                            context: context,
                            icon: Icons.compress_rounded,
                            title: 'Compresión',
                            description: 'Reduce el tamaño de tus archivos sin\nperder calidad',
                            toolCount: 2,
                            tools: [
                              ToolInfo('File Compressor', const FileCompressorScreen()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 120),
                  // Footer
                  Text(
                    '© 2024 ToolBox — La Navaja Suiza Digital',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      color: Colors.white30,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required int toolCount,
    required List<ToolInfo> tools,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: const Border(
            left: BorderSide(color: Color(0xFFEF4444), width: 4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFEF4444),
                  size: 28,
                ),
              ),
              const SizedBox(height: 24),
              // Title
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                description,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: Colors.white60,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              // Tool count and button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$toolCount herramientas',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: Colors.white60,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      _navigateToCategory(context, title, description, icon, tools);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ver todo',
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward,
                            color: Colors.white70,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCategory(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    List<ToolInfo> tools,
  ) {
    // Convertir ToolInfo a CategoryTool con colores apropiados
    final categoryTools = tools.map((tool) {
      Color iconColor;
      IconData toolIcon;
      
      if (tool.name.contains('Video Downloader')) {
        iconColor = const Color(0xFF06B6D4); // Cyan
        toolIcon = Icons.download_rounded;
      } else if (tool.name.contains('YouTube MP3')) {
        iconColor = const Color(0xFFEC4899); // Pink
        toolIcon = Icons.music_note_rounded;
      } else if (tool.name.contains('Video to MP3') || tool.name.contains('Música')) {
        iconColor = const Color(0xFFEC4899); // Pink
        toolIcon = Icons.music_note_rounded;
      } else if (tool.name.contains('Video Converter')) {
        iconColor = const Color(0xFF8B5CF6); // Purple
        toolIcon = Icons.videocam_rounded;
      } else if (tool.name.contains('PDF')) {
        iconColor = const Color(0xFFF59E0B); // Amber
        toolIcon = Icons.description_rounded;
      } else {
        iconColor = const Color(0xFF10B981); // Green
        toolIcon = Icons.compress_rounded;
      }

      String toolDescription;
      if (tool.name.contains('Video Downloader')) {
        toolDescription = 'Descarga videos de YouTube, Vimeo y más en alta calidad.';
      } else if (tool.name.contains('YouTube MP3')) {
        toolDescription = 'Descarga música de YouTube directamente como MP3.';
      } else if (tool.name.contains('Video to MP3') || tool.name.contains('Música')) {
        toolDescription = 'Convierte y descarga música de tus plataformas favoritas.';
      } else if (tool.name.contains('Video Converter')) {
        toolDescription = 'Convierte entre MP4, WebM, AVI, MOV y más formatos.';
      } else if (tool.name.contains('PDF')) {
        toolDescription = 'Convierte PDF a Word y Word a PDF al instante.';
      } else {
        toolDescription = 'Comprime imágenes, videos y documentos para ahorrar espacio.';
      }

      return CategoryTool(
        title: tool.name,
        description: toolDescription,
        icon: toolIcon,
        iconColor: iconColor,
        screen: tool.screen,
      );
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryScreen(
          title: title,
          description: description,
          categoryIcon: icon,
          tools: categoryTools,
        ),
      ),
    );
  }
}

class ToolInfo {
  final String name;
  final Widget screen;

  ToolInfo(this.name, this.screen);
}
