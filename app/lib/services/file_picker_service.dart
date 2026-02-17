import 'package:file_picker/file_picker.dart';

class FilePickerService {
  /// Pick a single video file
  Future<String?> pickVideoFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      return result?.files.single.path;
    } catch (e) {
      return null;
    }
  }

  /// Pick a PDF or Word document
  Future<String?> pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        allowMultiple: false,
      );

      return result?.files.single.path;
    } catch (e) {
      return null;
    }
  }

  /// Pick multiple files for compression
  Future<List<String>> pickMultipleFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      return result?.files
          .where((file) => file.path != null)
          .map((file) => file.path!)
          .toList() ?? [];
    } catch (e) {
      return [];
    }
  }

  /// Pick files of specific types
  Future<List<String>> pickFilesOfType(List<String> extensions) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
        allowMultiple: true,
      );

      return result?.files
          .where((file) => file.path != null)
          .map((file) => file.path!)
          .toList() ?? [];
    } catch (e) {
      return [];
    }
  }
}
