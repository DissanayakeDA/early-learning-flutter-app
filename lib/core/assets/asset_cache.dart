import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Single disk cache shared by [AssetPreloader] downloads and the
/// `AppAssets.image` / `CachedNetworkImageProvider` pipeline, so an asset
/// downloaded on the feature loading screen is never fetched twice.
///
/// A dedicated cache (instead of `DefaultCacheManager`) because the default
/// config evicts beyond 200 objects — one feature alone has hundreds of
/// images/audio clips, which would make the cache thrash and re-download.
class AssetCache {
  const AssetCache._();

  static const String key = 'brightStepsAssets';

  static final CacheManager manager = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 5000,
    ),
  );
}
