import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';

/// Result returned from the translation API.
class TranslationResult {
  const TranslationResult({
    required this.translatedText,
    required this.detectedSourceLang,
  });

  final String translatedText;
  final String detectedSourceLang;

  factory TranslationResult.fromJson(Map<String, dynamic> json) {
    return TranslationResult(
      translatedText: json['translatedText'] as String,
      detectedSourceLang: json['detectedSourceLang'] as String? ?? 'unknown',
    );
  }
}

/// Service that translates chat messages via the backend proxy.
///
/// Maintains an in-memory cache keyed by `"text:targetLang"` so that repeated
/// translations for the same text + language combo are instant.
class TranslationService {
  TranslationService({
    http.Client? client,
    AuthService? authService,
  })  : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// In-memory translation cache: `"$text:$targetLang"` → translated text.
  final Map<String, TranslationResult> _cache = {};

  /// Language display names for UI.
  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'si': 'සිංහල (Sinhala)',
    'ta': 'தமிழ் (Tamil)',
  };

  /// Returns the human-readable language name for a language code.
  static String languageName(String code) {
    return supportedLanguages[code] ?? code;
  }

  /// Returns the short display label for source lang detection.
  static String sourceLanguageLabel(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'si':
        return 'Sinhala';
      case 'ta':
        return 'Tamil';
      default:
        return code.toUpperCase();
    }
  }

  /// Translates [text] to [targetLang] via the backend proxy.
  ///
  /// Returns cached result if available.
  Future<TranslationResult> translate(String text, String targetLang) async {
    final cacheKey = '$text:$targetLang';

    // Return cached result if available
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    final token = await _authService.readToken();
    final url = Uri.parse('${ApiConfig.baseUrl}/chat/translate');

    final response = await _client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'text': text,
        'targetLang': targetLang,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Translation failed: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final result = TranslationResult.fromJson(data);

    // Cache the result
    _cache[cacheKey] = result;

    return result;
  }

  /// Clears the translation cache.
  void clearCache() {
    _cache.clear();
  }
}
