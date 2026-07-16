import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Launches the embedded Unity 3D "Toys Land" game.
///
/// The game ships as a native Android library (see `<repo root>/3d-game`), so
/// it opens as a full-screen native activity on top of the Flutter app and the
/// child returns here with the system back button. Only available on Android;
/// [launchToysLand] reports `false` elsewhere so callers can explain why.
class UnityLauncher {
  UnityLauncher._();

  static const MethodChannel _channel = MethodChannel('smartbuds/unity');

  /// Whether the current platform can run the embedded Unity game.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Opens the Toys Land game. Returns `true` if the game activity was
  /// launched, `false` when unsupported or the platform call failed.
  static Future<bool> launchToysLand() async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('launchToysLand');
      return true;
    } on PlatformException {
      return false;
    }
  }
}
