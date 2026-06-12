import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive.dart';

class AssetCacheService {
  /// Downloads a theme pack (ZIP) and extracts it locally for offline use.
  Future<bool> downloadAndExtractThemePack(String themeId, String zipUrl) async {
    try {
      // 1. Get local documents directory
      final dir = await getApplicationDocumentsDirectory();
      final themeDir = Directory('${dir.path}/themes/$themeId');
      
      // If already exists, we might want to skip or overwrite. For now, overwrite.
      if (await themeDir.exists()) {
        await themeDir.delete(recursive: true);
      }
      await themeDir.create(recursive: true);

      // 2. Download zip file
      final response = await http.get(Uri.parse(zipUrl));
      if (response.statusCode != 200) {
        return false;
      }

      // 3. Extract zip file
      final archive = ZipDecoder().decodeBytes(response.bodyBytes);
      for (final file in archive) {
        final filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          File('${themeDir.path}/$filename')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data);
        } else {
          Directory('${themeDir.path}/$filename').createSync(recursive: true);
        }
      }
      return true;
    } catch (e) {
      print('Error downloading theme pack: $e');
      return false;
    }
  }

  /// Returns the local file path for a downloaded asset, or null if not found.
  Future<String?> getLocalAssetPath(String themeId, String relativePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/themes/$themeId/$relativePath');
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }
}
