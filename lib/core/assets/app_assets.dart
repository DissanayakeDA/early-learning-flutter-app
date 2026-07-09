import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:video_player/video_player.dart';

import '../audio/media_focus.dart';
import '../config/asset_config.dart';
import 'asset_cache.dart';
import 'asset_preloader.dart';

/// Resolves media assets to either a remote (CloudFront/S3) source or the
/// bundled copy, based on [AssetConfig.useRemote].
///
/// Use these helpers instead of `Image.asset`, `AssetImage`, audioplayers'
/// `AssetSource`, and `VideoPlayerController.asset` so a single flag controls
/// where every image / audio / video clip is loaded from.
class AppAssets {
  const AppAssets._();

  /// Asset paths that ship inside the app bundle (from AssetManifest).
  ///
  /// Assets migrated to S3 were removed from the bundle, so they are not in
  /// this set and load from CloudFront. Assets added (or updated) locally
  /// after the migration ARE in the bundle and load from it directly — they
  /// don't exist on S3 yet. Once such an asset is uploaded to S3 and deleted
  /// from `assets/`, it automatically switches to remote loading.
  static Set<String> _bundled = const {};

  /// Loads the bundle's asset manifest. Call once in `main()` before `runApp`.
  /// If never called, every asset resolves remotely (pre-fallback behaviour).
  static Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _bundled = manifest.listAssets().toSet();
    } catch (_) {
      _bundled = const {};
    }
  }

  /// True when the asset should be fetched from CloudFront: remote loading is
  /// enabled and no local copy ships in the app bundle.
  static bool _remote(String assetPath) =>
      AssetConfig.useRemote && !_bundled.contains(_withAssetsPrefix(assetPath));

  /// Public view of [_remote], used by [AssetPreloader] to skip bundled
  /// assets when downloading a feature's manifest.
  static bool isRemote(String assetPath) => _remote(assetPath);

  /// Image provider for use with `Image(image: AppAssets.image(path))`,
  /// `DecorationImage(image: ...)`, etc.
  ///
  /// Remote images are cached on disk via [AssetCache] — the same cache the
  /// feature loading screen preloads into, so preloaded images render without
  /// touching the network.
  static ImageProvider image(String assetPath) {
    if (_remote(assetPath)) {
      return CachedNetworkImageProvider(
        AssetConfig.url(assetPath),
        cacheManager: AssetCache.manager,
      );
    }
    return AssetImage(assetPath);
  }

  /// audioplayers [Source] for `player.play(AppAssets.audioSource(path))`.
  ///
  /// Preloaded clips play from the cached local file; otherwise remote clips
  /// stream from CloudFront. audioplayers' [AssetSource] expects a path
  /// relative to `assets/` (no leading `assets/`), so we normalise before
  /// building the remote URL.
  static Source audioSource(String assetPath) {
    if (_remote(assetPath)) {
      final file = AssetPreloader.cachedFile(assetPath);
      if (file != null) return DeviceFileSource(file.path);
      return UrlSource(AssetConfig.url(_withAssetsPrefix(assetPath)));
    }
    return AssetSource(_withoutAssetsPrefix(assetPath));
  }

  /// A [VideoPlayerController] backed by the preloaded local file, the remote
  /// URL, or the bundled asset. Use exactly like
  /// `VideoPlayerController.asset(path)`.
  static VideoPlayerController videoController(String assetPath) {
    final VideoPlayerController controller;
    if (_remote(assetPath)) {
      final file = AssetPreloader.cachedFile(assetPath);
      controller = file != null
          ? VideoPlayerController.file(file)
          : VideoPlayerController.networkUrl(
              Uri.parse(AssetConfig.url(assetPath)),
            );
    } else {
      controller = VideoPlayerController.asset(assetPath);
    }
    // Mute the app-wide background music while this clip plays so the video's
    // own audio isn't fighting the music (released when it pauses/finishes or
    // the scene disposes the controller).
    MediaFocus.bindVideoController(controller);
    return controller;
  }

  /// SVG widget for use exactly like `SvgPicture.asset(path, ...)`.
  ///
  /// Loads from the network (CloudFront) when remote, otherwise from the
  /// bundle. Mirrors the common `SvgPicture.asset` named parameters.
  static Widget svg(
    String assetPath, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    AlignmentGeometry alignment = Alignment.center,
    ColorFilter? colorFilter,
    String? semanticsLabel,
    WidgetBuilder? placeholderBuilder,
  }) {
    if (_remote(assetPath)) {
      final file = AssetPreloader.cachedFile(assetPath);
      if (file != null) {
        return SvgPicture.file(
          file,
          key: key,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          colorFilter: colorFilter,
          semanticsLabel: semanticsLabel,
          placeholderBuilder: placeholderBuilder,
        );
      }
      return SvgPicture.network(
        AssetConfig.url(assetPath),
        key: key,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        colorFilter: colorFilter,
        semanticsLabel: semanticsLabel,
        placeholderBuilder: placeholderBuilder,
      );
    }
    return SvgPicture.asset(
      assetPath,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      colorFilter: colorFilter,
      semanticsLabel: semanticsLabel,
      placeholderBuilder: placeholderBuilder,
    );
  }

  /// Lottie animation widget for use exactly like `Lottie.asset(path, ...)`.
  ///
  /// Loads from the network (CloudFront) when remote, otherwise from the
  /// bundle. Mirrors the common `Lottie.asset` named parameters.
  static Widget lottie(
    String assetPath, {
    Key? key,
    double? width,
    double? height,
    BoxFit? fit,
    AlignmentGeometry? alignment,
    bool? repeat,
    bool? animate,
    ImageErrorWidgetBuilder? errorBuilder,
  }) {
    if (_remote(assetPath)) {
      final file = AssetPreloader.cachedFile(assetPath);
      if (file != null) {
        return Lottie.file(
          file,
          key: key,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          repeat: repeat,
          animate: animate,
          errorBuilder: errorBuilder,
        );
      }
      return Lottie.network(
        AssetConfig.url(assetPath),
        key: key,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        repeat: repeat,
        animate: animate,
        errorBuilder: errorBuilder,
      );
    }
    return Lottie.asset(
      assetPath,
      key: key,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      animate: animate,
      errorBuilder: errorBuilder,
    );
  }

  /// Loads a text/JSON asset as a string.
  ///
  /// When remote, fetches the file from CloudFront and decodes the bytes as
  /// UTF-8. We decode [http.Response.bodyBytes] explicitly because S3 serves
  /// JSON without a `charset`, so the `http` package would otherwise fall back
  /// to latin-1 and corrupt Sinhala/Tamil text. When local, reads the bundled
  /// copy via [rootBundle].
  static Future<String> loadString(String assetPath) async {
    if (_remote(assetPath)) {
      final file = AssetPreloader.cachedFile(assetPath);
      if (file != null) return file.readAsString();
      final response = await http.get(Uri.parse(AssetConfig.url(assetPath)));
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load asset "$assetPath" from CloudFront '
          '(HTTP ${response.statusCode}).',
        );
      }
      return utf8.decode(response.bodyBytes);
    }
    return rootBundle.loadString(assetPath);
  }

  static String _withAssetsPrefix(String path) =>
      path.startsWith('assets/') ? path : 'assets/$path';

  /// audioplayers' [AssetSource] resolves relative to `assets/`, so strip the
  /// prefix when a caller passes a full asset path.
  static String _withoutAssetsPrefix(String path) =>
      path.startsWith('assets/') ? path.substring('assets/'.length) : path;
}
