import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../services/youtube_downloader_service.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:file_picker/file_picker.dart';

class YoutubeMp3DownloaderScreen extends StatefulWidget {
  const YoutubeMp3DownloaderScreen({super.key});

  @override
  State<YoutubeMp3DownloaderScreen> createState() =>
      _YoutubeMp3DownloaderScreenState();
}

class _YoutubeMp3DownloaderScreenState
    extends State<YoutubeMp3DownloaderScreen> {
  final TextEditingController urlController = TextEditingController();
  String selectedQuality = '320 kbps';
  String? selectedFolder;
  int currentStep = 0;
  String? videoTitle;
  String? videoAuthor;
  String? videoDuration;
  String? downloadedFilePath;
  String? videoThumbnail;
  String? previewError;
  bool isLoadingPreview = false;
  Timer? _previewDebounce;
  int _previewRequestId = 0;

  final List<String> qualities = [
    '320 kbps',
    '256 kbps',
    '192 kbps',
    '128 kbps'
  ];

  @override
  void initState() {
    super.initState();
    urlController.addListener(_onUrlChanged);
  }

  void _onUrlChanged() {
    if (!mounted) return;
    setState(() {});

    _previewDebounce?.cancel();
    final url = urlController.text.trim();

    if (url.isEmpty) {
      setState(() {
        videoTitle = null;
        videoAuthor = null;
        videoThumbnail = null;
        previewError = null;
        isLoadingPreview = false;
      });
      return;
    }

    _previewDebounce = Timer(const Duration(milliseconds: 500), () {
      _fetchVideoPreview(url);
    });
  }

  bool _isYouTubeUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    return host.contains('youtube.com') || host.contains('youtu.be');
  }

  Future<void> _fetchVideoPreview(String url) async {
    if (!_isYouTubeUrl(url)) {
      if (!mounted) return;
      setState(() {
        videoTitle = null;
        videoAuthor = null;
        videoThumbnail = null;
        previewError = 'URL inválida de YouTube';
        isLoadingPreview = false;
      });
      return;
    }

    final currentRequestId = ++_previewRequestId;
    if (mounted) {
      setState(() {
        isLoadingPreview = true;
        previewError = null;
      });
    }

    try {
      final endpoint = Uri.parse(
          'https://noembed.com/embed?url=${Uri.encodeComponent(url)}');
      final response = await http.get(endpoint);

      if (currentRequestId != _previewRequestId || !mounted) return;

      if (response.statusCode != 200) {
        throw Exception('No se pudo obtener la previsualización');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      setState(() {
        videoTitle = (data['title'] as String?)?.trim();
        videoAuthor = (data['author_name'] as String?)?.trim();
        videoThumbnail = (data['thumbnail_url'] as String?)?.trim();
        previewError = null;
        isLoadingPreview = false;
      });
    } catch (_) {
      if (currentRequestId != _previewRequestId || !mounted) return;
      setState(() {
        videoTitle = null;
        videoAuthor = null;
        videoThumbnail = null;
        previewError = 'No se pudo cargar la previsualización';
        isLoadingPreview = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => YouTubeDownloaderService(),
      child: Consumer<YouTubeDownloaderService>(
        builder: (context, service, child) {
          return Scaffold(
            backgroundColor: const Color(0xFF0A0A0A),
            body: Column(
              children: [
                // Header
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                              'Descargador de Música',
                              style: GoogleFonts.roboto(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Descarga música de YouTube en formato MP3.',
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
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        // Input area
                        _buildInputSection(service),
                        const SizedBox(height: 32),
                        // Downloads list
                        Expanded(child: _buildDownloadsList(service)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleDownload(YouTubeDownloaderService service) async {
    final url = urlController.text.trim();
    if (url.isEmpty) return;

    service.addDownload(
      url: url,
      quality: selectedQuality,
      customFolder: selectedFolder,
    );

    // Clear URL for next download
    urlController.clear();
  }

  Widget _buildInputSection(YouTubeDownloaderService service) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: urlController,
            style: GoogleFonts.roboto(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Pega la URL de YouTube aquí...',
              hintStyle: GoogleFonts.roboto(color: Colors.white30),
              filled: true,
              fillColor: const Color(0xFF2A2A2A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixIcon: const Icon(Icons.link, color: Color(0xFFEC4899)),
            ),
          ),
          if (isLoadingPreview) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFEC4899),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Cargando previsualización...',
                  style: GoogleFonts.roboto(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ] else if (videoTitle != null || previewError != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF3A3A3A)),
              ),
              child: previewError != null
                  ? Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            previewError!,
                            style: GoogleFonts.roboto(
                              color: Colors.orange,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        if (videoThumbnail != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              videoThumbnail!,
                              width: 120,
                              height: 68,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 120,
                                height: 68,
                                color: const Color(0xFF1A1A1A),
                                child: const Icon(
                                  Icons.music_video,
                                  color: Colors.white38,
                                ),
                              ),
                            ),
                          ),
                        if (videoThumbnail != null) const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                videoTitle ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              if ((videoAuthor ?? '').isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  videoAuthor!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.roboto(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: qualities.map((quality) {
                    final isSelected = selectedQuality == quality;
                    return InkWell(
                      onTap: () => setState(() => selectedQuality = quality),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFEC4899)
                              : const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          quality,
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
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  String? path = await FilePicker.platform.getDirectoryPath();
                  if (path != null) {
                    setState(() => selectedFolder = path);
                  }
                },
                icon: const Icon(Icons.folder_open, color: Color(0xFFEC4899)),
                label: Text(
                  selectedFolder == null
                      ? 'Carpeta'
                      : path.basename(selectedFolder!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(color: Colors.white70),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF2A2A2A),
                  side: const BorderSide(color: Color(0xFF3A3A3A)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: urlController.text.trim().isEmpty
                    ? null
                    : () => _handleDownload(service),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEC4899),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.download, size: 20),
                    const SizedBox(width: 8),
                    Text('Descargar',
                        style: GoogleFonts.roboto(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadsList(YouTubeDownloaderService service) {
    if (service.downloads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.music_note_outlined, size: 64, color: Colors.white10),
            const SizedBox(height: 16),
            Text(
              'No hay descargas',
              style: GoogleFonts.roboto(
                fontSize: 18,
                color: Colors.white30,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Descargas (${service.downloads.length})',
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            TextButton.icon(
              onPressed: () => service.clearCompleted(),
              icon: const Icon(Icons.clear_all, size: 18),
              label: Text('Limpiar completadas', style: GoogleFonts.roboto()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: service.downloads.length,
            itemBuilder: (context, index) {
              final download =
                  service.downloads[service.downloads.length - 1 - index];
              return _buildDownloadItem(download);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDownloadItem(DownloadTask download) {
    IconData statusIcon;
    Color statusColor;
    String statusText;

    switch (download.status) {
      case DownloadStatus.waiting:
        statusIcon = Icons.hourglass_empty;
        statusColor = Colors.orange;
        statusText = 'Esperando...';
        break;
      case DownloadStatus.downloading:
        statusIcon = Icons.download;
        statusColor = const Color(0xFFEC4899);
        statusText = '${(download.progress * 100).toInt()}%';
        break;
      case DownloadStatus.completed:
        statusIcon = Icons.check_circle;
        statusColor = Colors.green;
        statusText = 'Completado';
        break;
      case DownloadStatus.error:
        statusIcon = Icons.error;
        statusColor = Colors.red;
        statusText = 'Error';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      download.title ?? 'Descargando...',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusText,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (download.status == DownloadStatus.completed)
                IconButton(
                  onPressed: () async {
                    if (download.filePath != null) {
                      final directory = path.dirname(download.filePath!);
                      if (Platform.isWindows) {
                        await Process.run('explorer', [directory]);
                      }
                    }
                  },
                  icon: const Icon(Icons.folder_open, size: 20),
                  color: Colors.white60,
                ),
              IconButton(
                onPressed: () {
                  // Implement remove download logic
                },
                icon: const Icon(Icons.close, size: 20),
                color: Colors.white30,
              ),
            ],
          ),
          if (download.status == DownloadStatus.downloading) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: download.progress,
              backgroundColor: const Color(0xFF2A2A2A),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFEC4899)),
            ),
          ],
          if (download.status == DownloadStatus.error &&
              download.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              download.errorMessage!,
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _previewDebounce?.cancel();
    urlController.removeListener(_onUrlChanged);
    urlController.dispose();
    super.dispose();
  }
}
