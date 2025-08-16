import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileUtils {
  static Future<String> createTempFilePath(String prefix) async {
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${tempDir.path}/${prefix}_$timestamp.png';
  }
  
  static Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}