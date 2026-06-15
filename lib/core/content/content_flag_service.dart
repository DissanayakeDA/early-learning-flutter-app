import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../../features/auth/data/services/auth_service.dart';

/// Reads the super-admin content on/off flags and exposes them to the app.
///
/// The flag *state* lives on the backend (so one admin controls every device);
/// the content itself stays defined in code. Screens ask [isEnabled] — a cheap,
/// synchronous check against an in-memory set of disabled keys that is loaded
/// from local storage at startup and refreshed from the backend in the
/// background. Default is *enabled*, so content never vanishes just because the
/// device is offline or the flags haven't loaded yet.
class ContentFlagService {
  ContentFlagService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  static const _cacheKey = 'content.disabledKeys';

  /// Keys an admin has switched off. Shared across all instances so a refresh
  /// anywhere is visible everywhere.
  static Set<String> _disabled = <String>{};

  /// Whether [key] should be shown. Safe default (true) until proven disabled.
  static bool isEnabled(String key) => !_disabled.contains(key);

  /// The current disabled set (read-only snapshot).
  static Set<String> get disabledKeys => Set.unmodifiable(_disabled);

  /// Load the last-known disabled set from local storage. Call once at startup
  /// so the first frame already reflects the admin's choices while offline.
  Future<void> loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_cacheKey);
    if (raw != null) _disabled = raw.toSet();
  }

  /// Fetch the latest disabled set from the backend and cache it. Safe to call
  /// fire-and-forget: on any network/parse error the cached set is left intact.
  Future<void> refresh() async {
    try {
      final response = await _client
          .get(
            Uri.parse('${ApiConfig.baseUrl}/content/flags'),
            headers: await _headers(),
          )
          .timeout(ApiConfig.timeout);
      if (response.statusCode != 200) return;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final disabled = (json['disabled'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toSet();
      _disabled = disabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_cacheKey, disabled.toList());
    } catch (_) {
      // Keep the cached set on error.
    }
  }

  // ── Super-admin operations ─────────────────────────────────────────────────

  /// GET /content/catalog — the full toggle catalog with each item's state.
  Future<List<ContentCatalogGroup>> fetchCatalog() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/content/catalog'),
          headers: await _headers(),
        )
        .timeout(ApiConfig.timeout);
    if (response.statusCode != 200) {
      throw const ContentFlagException('කාණ්ඩ ලැයිස්තුව ලබා ගත නොහැක.');
    }
    final raw = jsonDecode(response.body) as List<dynamic>;
    return raw
        .map((e) => ContentCatalogGroup.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// PATCH /content/flags/:key — turn one content key on or off. Updates the
  /// in-memory set so the admin's own app reflects the change immediately.
  Future<void> setFlag(String key, bool enabled) async {
    final response = await _client
        .patch(
          Uri.parse('${ApiConfig.baseUrl}/content/flags/$key'),
          headers: await _headers(),
          body: jsonEncode({'enabled': enabled}),
        )
        .timeout(ApiConfig.timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ContentFlagException('වෙනස සුරැකිය නොහැක.');
    }
    if (enabled) {
      _disabled.remove(key);
    } else {
      _disabled.add(key);
    }
  }

  Future<Map<String, String>> _headers() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}

/// A group of toggleable items as returned by GET /content/catalog.
class ContentCatalogGroup {
  const ContentCatalogGroup({required this.group, required this.items});

  final String group;
  final List<ContentCatalogItem> items;

  factory ContentCatalogGroup.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ContentCatalogGroup(
      group: json['group'] as String? ?? '',
      items: rawItems
          .map((e) => ContentCatalogItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ContentCatalogItem {
  ContentCatalogItem({
    required this.key,
    required this.label,
    required this.enabled,
  });

  final String key;
  final String label;
  bool enabled;

  factory ContentCatalogItem.fromJson(Map<String, dynamic> json) {
    return ContentCatalogItem(
      key: json['key'] as String,
      label: json['label'] as String? ?? json['key'] as String,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

class ContentFlagException implements Exception {
  const ContentFlagException(this.message);
  final String message;

  @override
  String toString() => message;
}
