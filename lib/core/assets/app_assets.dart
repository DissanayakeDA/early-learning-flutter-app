import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:video_player/video_player.dart';

import '../config/asset_config.dart';

/// Resolves media assets to either a remote (CloudFront/S3) source or the
/// bundled copy, based on [AssetConfig.useRemote].
///
/// Use these helpers instead of `Image.asset`, `AssetImage`, audioplayers'
/// `AssetSource`, and `VideoPlayerController.asset` so a single flag controls
/// where every image / audio / video clip is loaded from.
class AppAssets {
  const AppAssets._();

  /// Image provider for use with `Image(image: AppAssets.image(path))`,
  /// `DecorationImage(image: ...)`, etc.
  ///
  /// Remote images are cached on disk via `cached_network_image`.
  static ImageProvider image(String assetPath) {
    if (AssetConfig.useRemote) {
      return CachedNetworkImageProvider(AssetConfig.url(assetPath));
    }
    return AssetImage(assetPath);
  }

  /// audioplayers [Source] for `player.play(AppAssets.audioSource(path))`.
  ///
  /// audioplayers' [AssetSource] expects a path relative to `assets/` (no
  /// leading `assets/`), so we normalise before building the remote URL.
  static Source audioSource(String assetPath) {
    if (AssetConfig.useRemote) {
      return UrlSource(AssetConfig.url(_withAssetsPrefix(assetPath)));
    }
    return AssetSource(assetPath);
  }

  /// A [VideoPlayerController] backed by either the remote URL or the bundled
  /// asset. Use exactly like `VideoPlayerController.asset(path)`.
  static VideoPlayerController videoController(String assetPath) {
    if (AssetConfig.useRemote) {
      return VideoPlayerController.networkUrl(
        Uri.parse(AssetConfig.url(assetPath)),
      );
    }
    return VideoPlayerController.asset(assetPath);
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
    if (AssetConfig.useRemote) {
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
    if (AssetConfig.useRemote) {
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
    if (AssetConfig.useRemote) {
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
}
