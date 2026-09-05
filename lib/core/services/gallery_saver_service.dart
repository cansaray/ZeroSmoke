import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class GallerySaverService {
  /// Saves certificate image bytes directly to Pictures/ZeroSmoke or shares via Scoped Storage
  static Future<String> saveImageToGallery(Uint8List imageBytes, {String title = 'Certificate'}) async {
    final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final String fileName = 'ZeroSmoke_${title.replaceAll(' ', '_')}_$timestamp.png';

    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        // Scoped Storage saving via Path Provider Pictures directory or Printing Share
        final Directory? picturesDir = await getExternalStorageDirectory();
        if (picturesDir != null) {
          final Directory targetFolder = Directory('${picturesDir.path}/Pictures/ZeroSmoke');
          if (!await targetFolder.exists()) {
            await targetFolder.create(recursive: true);
          }
          final File imageFile = File('${targetFolder.path}/$fileName');
          await imageFile.writeAsBytes(imageBytes);
          return imageFile.path;
        }
      }
    } catch (_) {
      // Fallback
    }

    // Fallback: Share or save via Printing API
    await Printing.sharePdf(
      bytes: imageBytes,
      filename: fileName,
    );
    return fileName;
  }
}
