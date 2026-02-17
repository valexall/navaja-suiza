import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;

enum DownloadStatus { waiting, downloading, completed, error }

class DownloadTask {
  final String id;
  final String url;
  final String quality;
  final String? customFolder;
  DownloadStatus status;
  double progress;
  String? title;
  String? author;
  String? filePath;
  String? errorMessage;

  DownloadTask({
    required this.id,
    required this.url,
    required this.quality,
    this.customFolder,
    this.status = DownloadStatus.waiting,
    this.progress = 0.0,
    this.title,
    this.author,
    this.filePath,
    this.errorMessage,
  });
}

class YouTubeDownloaderService extends ChangeNotifier {
  final List<DownloadTask> _downloads = [];

  List<DownloadTask> get downloads => _downloads;
  bool get hasActiveDownloads =>
      _downloads.any((d) => d.status == DownloadStatus.downloading);

  void addDownload({
    required String url,
    required String quality,
    String? customFolder,
  }) {
    final task = DownloadTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: url,
      quality: quality,
      customFolder: customFolder,
      status: DownloadStatus.waiting,
    );

    _downloads.add(task);
    notifyListeners();

    // Start download
    _processDownload(task);
  }

  void removeDownload(String id) {
    _downloads.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  void clearCompleted() {
    _downloads.removeWhere((d) =>
        d.status == DownloadStatus.completed ||
        d.status == DownloadStatus.error);
    notifyListeners();
  }

  Future<void> _processDownload(DownloadTask task) async {
    try {
      task.status = DownloadStatus.downloading;
      task.progress = 0.0;
      notifyListeners();

      if (kDebugMode) print('🎵 Iniciando descarga: ${task.url}');

      // Ensure yt-dlp exists
      final ytDlpPath = await _ensureYtDlp();
      if (kDebugMode) print('✅ yt-dlp listo: $ytDlpPath');

      // Get download directory
      final directory = await _getDownloadDirectory(task.customFolder);
      if (kDebugMode) print('📁 Carpeta: ${directory.path}');

      // Generate unique filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final outputTemplate =
          path.join(directory.path, '%(title)s-$timestamp.%(ext)s');

      // Convert quality string to yt-dlp format
      String audioQuality = '0'; // Default best
      if (task.quality.contains('320')) {
        audioQuality = '320K';
      } else if (task.quality.contains('256')) {
        audioQuality = '256K';
      } else if (task.quality.contains('192')) {
        audioQuality = '192K';
      } else if (task.quality.contains('128')) {
        audioQuality = '128K';
      }

      if (kDebugMode) print('🎵 Calidad seleccionada: $audioQuality');

      // Run yt-dlp - download and convert to MP3
      final process = await Process.start(
        ytDlpPath,
        [
          '--extract-audio',
          '--audio-format',
          'mp3',
          '--audio-quality',
          audioQuality,
          '--output',
          outputTemplate,
          '--no-playlist',
          '--newline',
          task.url,
        ],
      );

      String? downloadedFile;
      final outputBuffer = StringBuffer();

      process.stdout.transform(utf8.decoder).listen((data) {
        outputBuffer.write(data);
        if (kDebugMode) print('📺 $data');

        // Parse progress
        if (data.contains('%')) {
          final match = RegExp(r'(\d+\.?\d*)%').firstMatch(data);
          if (match != null) {
            task.progress = double.parse(match.group(1)!) / 100;
            notifyListeners();
          }
        }

        // Extract final MP3 file path
        if (data.contains('[ExtractAudio] Destination:')) {
          // Extract and clean the file path
          final rawPath = data.split('Destination:').last.trim();
          // Remove any trailing newlines or carriage returns
          downloadedFile = rawPath.split('\n').first.split('\r').first.trim();
          if (kDebugMode) print('🎯 Archivo MP3 detectado: $downloadedFile');
        } else if (data.contains('[download] Destination:') && 
                   (data.contains('.mp3') || data.contains('.m4a'))) {
          // Only capture if it's already an audio file
          final rawPath = data.split('Destination:').last.trim();
          downloadedFile = rawPath.split('\n').first.split('\r').first.trim();
          if (kDebugMode) print('🎯 Archivo de audio detectado: $downloadedFile');
        } else if (data.contains('has already been downloaded')) {
          final match =
              RegExp(r'\[download\] (.+?) has already').firstMatch(data);
          if (match != null) {
            downloadedFile = path.join(directory.path, match.group(1)!);
          }
        }
      });

      process.stderr.transform(utf8.decoder).listen((data) {
        if (kDebugMode) print('⚠️ $data');
      });

      final exitCode = await process.exitCode;

      if (exitCode != 0) {
        throw Exception('Descarga falló. Verifica la URL.');
      }

      // Wait a moment for file to be fully written to disk
      await Future.delayed(const Duration(milliseconds: 500));

      if (kDebugMode) print('🔍 Buscando archivo descargado en: ${directory.path}');

      // Always find the latest audio file instead of relying on yt-dlp output
      // because Windows can change special characters in filenames
      downloadedFile = await _findLatestAudio(directory);

      if (downloadedFile == null) {
        throw Exception('No se encontró el archivo descargado');
      }

      final String filePath = downloadedFile!;
      
      if (kDebugMode) print('✅ Archivo encontrado: $filePath');

      task.title = path.basenameWithoutExtension(filePath);
      task.author = 'YouTube';
      task.filePath = filePath;
      task.status = DownloadStatus.completed;
      task.progress = 1.0;

      if (kDebugMode) print('✅ Descarga completada: $filePath');

      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('❌ Error: $e');
      task.status = DownloadStatus.error;
      task.errorMessage = _parseError(e);
      notifyListeners();
    }
  }

  Future<String> _ensureYtDlp() async {
    final appDir = await getApplicationDocumentsDirectory();
    final ytDlpPath = path.join(appDir.path, 'yt-dlp.exe');

    if (!await File(ytDlpPath).exists()) {
      if (kDebugMode) print('⬇️ Descargando yt-dlp...');
      const url =
          'https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        await File(ytDlpPath).writeAsBytes(response.bodyBytes);
        if (kDebugMode) print('✅ yt-dlp descargado');
      } else {
        throw Exception('No se pudo descargar yt-dlp');
      }
    }

    return ytDlpPath;
  }

  Future<String?> _findLatestAudio(Directory directory) async {
    try {
      final files = directory
          .listSync()
          .whereType<File>()
          .where((f) =>
              f.path.endsWith('.mp3') ||
              f.path.endsWith('.m4a') ||
              f.path.endsWith('.webm') ||
              f.path.endsWith('.opus'))
          .toList();

      if (files.isEmpty) return null;

      files.sort(
          (a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      return files.first.path;
    } catch (e) {
      return null;
    }
  }

  String _parseError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('Timeout')) {
      return 'La conexión tardó mucho. Intenta de nuevo.';
    } else if (msg.contains('descargar yt-dlp')) {
      return 'No se pudo descargar la herramienta. Verifica tu internet.';
    } else if (msg.contains('Descarga falló')) {
      return 'Error al descargar. Verifica que la URL sea válida.';
    }
    return 'Error: ${msg.length > 80 ? msg.substring(0, 80) : msg}';
  }

  Future<Directory> _getDownloadDirectory([String? customPath]) async {
    // Use custom path if provided
    if (customPath != null) {
      final customDir = Directory(customPath);
      if (await customDir.exists()) {
        return customDir;
      }
    }

    // Default to Windows Downloads folder
    if (Platform.isWindows) {
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        final downloadsDir = Directory(path.join(userProfile, 'Downloads'));
        if (await downloadsDir.exists()) {
          return downloadsDir;
        }
      }
    }
    // Fallback to documents directory
    return await getApplicationDocumentsDirectory();
  }
}
