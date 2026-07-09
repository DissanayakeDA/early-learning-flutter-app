import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether this device has completed the one-time whole-app asset
/// download (shown after the user registers / first signs in) plus the list of
/// asset paths that download covered.
///
/// The flag gates `InitialAssetDownloadScreen` in the auth flow: once set, the
/// user goes straight to the home screen on later launches. The saved path list
/// lets `AssetPreloader.rehydrateFromCache` re-index the on-disk cache at launch
/// — even fully offline — so audio/video/SVG/Lottie keep playing locally.
class AssetPreloadStore {
  const AssetPreloadStore._();

  /// Bumped if the download semantics change and every device should re-run it.
  static const _doneKey = 'assets.preloaded.v1';
  static const _manifestFileName = 'preload_all_manifest.json';

  /// Whether the whole-app download has completed on this device.
  static Future<bool> isDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_doneKey) ?? false;
  }

  /// Marks the whole-app download complete so the gate is skipped from now on.
  static Future<void> markDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, true);
  }

  /// Clears the flag (e.g. for a "re-download assets" action). The cached files
  /// themselves are left in place.
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_doneKey);
  }

  /// Stores the manifest path list downloaded this run so a later launch can
  /// re-index the cache without re-fetching the manifest from the CDN.
  static Future<void> saveManifest(List<String> paths) async {
    try {
      final file = await _manifestFile();
      await file.writeAsString(jsonEncode(paths));
    } catch (e) {
      debugPrint('AssetPreloadStore: failed to save manifest: $e');
    }
  }

  /// Reads the previously saved manifest path list, or `null` if none/unreadable.
  static Future<List<String>?> readSavedManifest() async {
    try {
      final file = await _manifestFile();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return null;
      return decoded.map((e) => e.toString()).toList(growable: false);
    } catch (e) {
      debugPrint('AssetPreloadStore: failed to read saved manifest: $e');
      return null;
    }
  }

  static Future<File> _manifestFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$_manifestFileName');
  }
}
