import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AssetService> assetServiceProvider = Provider<AssetService>((ProviderRef<AssetService> ref) => AssetService());

class AssetService {
  Future<String> getThemeCachePath() async {
    // Using applicationCacheDirectory for temporary but persistent-ish theme data
    final Directory directory = await getApplicationCacheDirectory();
    final String path = p.join(directory.path, 'themes');
    final Directory dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return path;
  }

  Future<bool> isThemeDownloaded(String themeId) async {
    final String cachePath = await getThemeCachePath();
    final String themePath = p.join(cachePath, themeId);
    return await Directory(themePath).exists();
  }

  Future<void> downloadAndExtractTheme(String themeId, String url, {Function(double)? onProgress}) async {
    final String cachePath = await getThemeCachePath();
    final String themePath = p.join(cachePath, themeId);
    final Directory themeDir = Directory(themePath);

    if (await themeDir.exists()) {
      // For now, if it exists, we assume it's complete. 
      // In production, we'd check hash or version.
      return;
    }

    try {
      final http.Response response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Uint8List bytes = response.bodyBytes;
        final Archive archive = ZipDecoder().decodeBytes(bytes);

        for (final ArchiveFile file in archive) {
          final String filename = file.name;
          if (file.isFile) {
            final List<int> data = file.content as List<int>;
            final String filePath = p.join(themePath, filename);
            File(filePath)
              ..createSync(recursive: true)
              ..writeAsBytesSync(data);
          } else {
            Directory(p.join(themePath, filename)).createSync(recursive: true);
          }
        }
      } else {
        throw Exception('Failed to download theme: ${response.statusCode}');
      }
    } catch (e) {
      // Cleanup on failure
      if (await themeDir.exists()) {
        await themeDir.delete(recursive: true);
      }
      rethrow;
    }
  }

  Future<List<String>> getThemeFrames(String themeId) async {
    final String cachePath = await getThemeCachePath();
    final String themePath = p.join(cachePath, themeId);
    final Directory themeDir = Directory(themePath);

    if (!await themeDir.exists()) {
      return <String>[];
    }

    final List<FileSystemEntity> entities = themeDir.listSync(recursive: true);
    final List<String> files = entities
        .whereType<File>()
        .where((File file) => file.path.endsWith('.png') || file.path.endsWith('.jpg') || file.path.endsWith('.jpeg'))
        .map((File file) => file.path)
        .toList();
    
    // Sort files to ensure frames are in order.
    // This handles frames like 1.png, 2.png... or frame_01.png correctly if sorted naturally.
    // For now, we'll use a simple sort which works for zero-padded names.
    files.sort((String a, String b) => p.basename(a).compareTo(p.basename(b)));
    return files;
  }

  Future<void> clearCache() async {
    final String cachePath = await getThemeCachePath();
    final Directory dir = Directory(cachePath);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
