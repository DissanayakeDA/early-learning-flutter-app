import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../config/asset_config.dart';
import 'app_assets.dart';
import 'asset_cache.dart';

/// Snapshot of an in-flight feature preload, for driving a progress UI.
@immutable
class AssetPreloadProgress {
  const AssetPreloadProgress({
    required this.completedFiles,
    required this.totalFiles,
    required this.fraction,
  });

  /// Files fully downloaded (or already cached) so far.
  final int completedFiles;

  /// Total files in this preload batch.
  final int totalFiles;

  /// Overall progress in `0.0 – 1.0`, byte-aware within each file.
  final double fraction;

  /// Whole-number percentage (`0 – 100`) for display.
  int get percent => (fraction * 100).clamp(0, 100).round();
}

/// Outcome of [AssetPreloader.preload].
@immutable
class AssetPreloadResult {
  const AssetPreloadResult({
    required this.totalFiles,
    required this.failedPaths,
    required this.cancelled,
  });

  final int totalFiles;

  /// Asset paths that could not be downloaded after retrying.
  final List<String> failedPaths;

  /// True when the caller's `isCancelled` stopped the preload early.
  final bool cancelled;

  bool get isComplete => !cancelled && failedPaths.isEmpty;

  /// True when nothing came down at all — almost certainly no connectivity.
  bool get isTotalFailure =>
      totalFiles > 0 && failedPaths.length == totalFiles;
}

/// Downloads a feature's remote (CloudFront) assets into [AssetCache] before
/// the feature is entered, reporting percentage progress along the way.
///
/// Also keeps an in-memory index of asset path → cached [File] that
/// `AppAssets` consults, so audio/video/SVG/Lottie play from the local file
/// instead of streaming from the network. The index only holds entries for
/// assets that went through [preload] this app session — which is guaranteed
/// for any feature entered through `FeatureLoadingScreen` (cached files
/// complete instantly, so repeat visits re-index in milliseconds).
class AssetPreloader {
  const AssetPreloader._();

  static final Map<String, File> _localFiles = {};

  /// Local cached copy of [assetPath] if it was preloaded this session.
  static File? cachedFile(String assetPath) =>
      _localFiles[_normalize(assetPath)];

  /// Rebuilds the in-memory path→[File] index from files already on disk in
  /// [AssetCache], **without touching the network**. For assets missing from
  /// the cache nothing is added (they keep streaming on demand).
  ///
  /// The index is otherwise only populated by [preload] within the session
  /// that downloaded the files, so after an app restart audio/video/SVG/Lottie
  /// would fall back to CloudFront even though the bytes are cached on disk.
  /// Call this on launch for a user who has already completed the one-time
  /// whole-app download (see `AssetPreloadStore`) so those assets play locally
  /// and keep working offline. Cheap and safe to run unawaited in the
  /// background — assets accessed before their entry lands just stream once.
  static Future<void> rehydrateFromCache(List<String> assetPaths) async {
    final paths = assetPaths
        .map(_normalize)
        .toSet()
        .where(AppAssets.isRemote)
        .where((p) => !_localFiles.containsKey(p));
    for (final path in paths) {
      try {
        final info = await AssetCache.manager.getFileFromCache(
          AssetConfig.url(path),
        );
        if (info != null) _localFiles[path] = info.file;
      } catch (_) {
        // Ignore a single unreadable cache entry; the asset streams on demand.
      }
    }
  }

  /// Fetches the preload manifest for [featureKey] — a JSON list of asset
  /// paths uploaded to `assets/preload/<featureKey>.json` on the CDN (see
  /// `tools/generate_preload_manifest.ps1`).
  ///
  /// Accepts either a bare JSON array or `{"assets": [...]}`.
  static Future<List<String>> loadManifest(String featureKey) async {
    final raw = await AppAssets.loadString('assets/preload/$featureKey.json');
    final decoded = jsonDecode(raw);
    final entries = decoded is Map ? decoded['assets'] : decoded;
    if (entries is! List) {
      throw FormatException(
        'Preload manifest for "$featureKey" has no asset list.',
      );
    }
    return entries.map((e) => e.toString()).toList(growable: false);
  }

  /// Downloads every remote asset in [assetPaths] (bundled ones are skipped),
  /// up to [concurrency] files in parallel. Already-cached files complete
  /// instantly. Each file is retried a few times — with a per-attempt idle
  /// timeout so a stalled connection can't hang the batch — before being
  /// reported in [AssetPreloadResult.failedPaths].
  ///
  /// [onProgress] fires whenever the displayed percentage or completed file
  /// count changes. Return `true` from [isCancelled] (e.g. the loading screen
  /// was popped) to stop starting new downloads.
  static Future<AssetPreloadResult> preload(
    List<String> assetPaths, {
    void Function(AssetPreloadProgress progress)? onProgress,
    bool Function()? isCancelled,
    int concurrency = 6,
  }) async {
    final paths = assetPaths
        .map(_normalize)
        .toSet()
        .where(AppAssets.isRemote)
        .toList(growable: false);

    final total = paths.length;
    final perFile = List<double>.filled(total, 0);
    final failed = <String>[];
    var completed = 0;
    var lastPercent = -1;
    var lastCompleted = -1;

    void emit() {
      if (onProgress == null) return;
      var sum = 0.0;
      for (final p in perFile) {
        sum += p;
      }
      final fraction = total == 0 ? 1.0 : sum / total;
      final percent = (fraction * 100).round();
      if (percent == lastPercent && completed == lastCompleted) return;
      lastPercent = percent;
      lastCompleted = completed;
      onProgress(AssetPreloadProgress(
        completedFiles: completed,
        totalFiles: total,
        fraction: fraction,
      ));
    }

    emit();
    if (total == 0) {
      return const AssetPreloadResult(
        totalFiles: 0,
        failedPaths: [],
        cancelled: false,
      );
    }

    var next = 0;
    var cancelled = false;

    Future<void> worker() async {
      while (true) {
        if (isCancelled?.call() ?? false) {
          cancelled = true;
          return;
        }
        final index = next++;
        if (index >= total) return;
        final path = paths[index];
        final ok = await _fetch(path, (p) {
          perFile[index] = p;
          emit();
        });
        if (ok) {
          completed++;
        } else {
          perFile[index] = 0;
          failed.add(path);
        }
        emit();
      }
    }

    await Future.wait(
      List.generate(concurrency.clamp(1, total), (_) => worker()),
    );

    return AssetPreloadResult(
      totalFiles: total,
      failedPaths: failed,
      cancelled: cancelled,
    );
  }

  /// Max time to wait for the *next* download chunk before treating the
  /// connection as stalled. This is an idle timeout — it resets on every
  /// progress event — so a slow-but-progressing download is never killed, only
  /// a socket that has gone silent (the cause of the screen freezing near the
  /// end on flaky mobile links). On timeout the attempt is abandoned and
  /// retried; after the last retry the file is reported failed and the batch
  /// moves on instead of hanging forever.
  static const Duration _idleTimeout = Duration(seconds: 25);

  /// Downloads (or re-uses from cache) a single asset, reporting per-file
  /// progress `0.0 – 1.0`. Retried a couple of times (with an idle timeout per
  /// attempt) before giving up.
  static Future<bool> _fetch(
    String path,
    void Function(double progress) onFileProgress,
  ) async {
    final url = AssetConfig.url(path);
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final cached = await AssetCache.manager.getFileFromCache(url);
        if (cached != null) {
          _localFiles[path] = cached.file;
          onFileProgress(1);
          return true;
        }
        final stream = AssetCache.manager
            .getFileStream(url, withProgress: true)
            .timeout(_idleTimeout);
        await for (final response in stream) {
          if (response is DownloadProgress) {
            final totalSize = response.totalSize;
            if (totalSize != null && totalSize > 0) {
              onFileProgress(
                (response.downloaded / totalSize).clamp(0.0, 1.0),
              );
            }
          } else if (response is FileInfo) {
            _localFiles[path] = response.file;
            onFileProgress(1);
            return true;
          }
        }
      } catch (e) {
        debugPrint('AssetPreloader: failed "$path" (attempt ${attempt + 1}): '
            '$e');
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
    return false;
  }

  static String _normalize(String path) =>
      path.startsWith('assets/') ? path : 'assets/$path';
}
