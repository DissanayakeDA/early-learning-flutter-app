import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Central place for backend connection settings.
///
/// The NestJS API (`early-learning-api`) mounts every route under the `/api`
/// global prefix, so all requests target `<host>/api`. It listens on the port
/// its `.env` sets via `PORT`, defaulting to 4225 (see `src/main.ts`) — keep
/// [_port] in step with that value or every request fails to connect.
class ApiConfig {
  const ApiConfig._();

  static const int _port = 4225;

  /// Resolves the right host for the platform you are running on:
  ///   * Android emulator → `10.0.2.2` (its alias for the host machine)
  ///   * Everything else (iOS sim, desktop, web) → `localhost`
  ///
  /// When testing on a physical device, override this with your computer's LAN
  /// IP (e.g. `http://192.168.1.5:4225/api`) via [overrideBaseUrl].
  static String? overrideBaseUrl;

  static String get baseUrl {
    if (overrideBaseUrl != null) return overrideBaseUrl!;

    // Using 10.0.2.2 since it's the standard emulator loopback and avoids firewall issues.
    final host = !kIsWeb && Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:$_port/api';
  }

  static Duration get timeout => const Duration(seconds: 15);
}
