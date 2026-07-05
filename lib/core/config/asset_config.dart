/// Central place for where the app loads its media assets (images, audio,
/// video) from.
///
/// Assets were originally bundled inside the app. They are now also hosted on
/// S3 (`smartbuds-assests-prod`) and served through CloudFront. The object keys
/// on S3 mirror the local bundle layout, e.g. the local asset
/// `assets/images/foo.png` lives at `<cdnBaseUrl>/assets/images/foo.png`.
///
/// Flip [useRemote] to `false` to fall back to the bundled copies (useful for
/// offline builds or local debugging).
class AssetConfig {
  const AssetConfig._();

  /// When `true`, media is fetched from CloudFront. When `false`, the bundled
  /// asset is used instead.
  static bool useRemote = true;

  /// CloudFront distribution domain that fronts the S3 bucket.
  ///
  /// IMPORTANT: replace this with your real distribution domain (no trailing
  /// slash), e.g. `https://d1234abcd.cloudfront.net`.
  static const String cdnBaseUrl = 'https://d1j8pd2ge8nx7w.cloudfront.net';

  /// Builds the full remote URL for a bundled asset path.
  ///
  /// Pass the same path you would give to `Image.asset` / `pubspec.yaml`,
  /// e.g. `assets/images/foo.png`.
  static String url(String assetPath) {
    final path =
        assetPath.startsWith('/') ? assetPath.substring(1) : assetPath;
    return '$cdnBaseUrl/$path';
  }
}
