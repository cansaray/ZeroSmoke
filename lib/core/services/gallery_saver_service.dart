import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class GallerySaverService {
  /// Saves certificate image bytes directly to app storage / Pictures directory
  static Future<String> saveImageToGallery(Uint8List imageBytes, {String title = 'Certificate'}) async {
    final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final String fileName = 'ZeroSmoke_${title.replaceAll(' ', '_')}_$timestamp.png';

    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        Directory? targetDir;
        if (Platform.isAndroid) {
          targetDir = await getExternalStorageDirectory();
        } else {
          targetDir = await getApplicationDocumentsDirectory();
        }

        if (targetDir != null) {
          final Directory folder = Directory('${targetDir.path}/Pictures/ZeroSmoke');
          if (!await folder.exists()) {
            await folder.create(recursive: true);
          }
          final File imageFile = File('${folder.path}/$fileName');
          await imageFile.writeAsBytes(imageBytes);
          return imageFile.path;
        }
      }
    } catch (e) {
      debugPrint('GallerySaverService storage save fallback: $e');
    }

    // Fallback: Save to temporary directory
    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File('${tempDir.path}/$fileName');
    await tempFile.writeAsBytes(imageBytes);
    return tempFile.path;
  }
}
