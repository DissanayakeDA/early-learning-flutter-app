import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/api_config.dart';
import '../models/auth_models.dart';

/// Talks to the NestJS auth endpoints and persists the session token locally.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _tokenKey = 'auth.accessToken';

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
      };

  // ── Session persistence ──────────────────────────────────────────────────

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── Endpoints ────────────────────────────────────────────────────────────

  // ── Demo mode ────────────────────────────────────────────────────────────
  static const _demoEmail = 'parent@example.com';
  static const _demoPassword = 'Password123';
  static const _demoToken = 'demo-offline-token-12345';

  static AuthResult _demoAuthResult() {
    return AuthResult(
      message: 'Demo login successful',
      accessToken: _demoToken,
      user: AuthUser(
        id: 'demo-parent-001',
        name: 'Demo Parent',
        email: _demoEmail,
        role: 'PARENT',
        children: [
          ChildProfile(
            id: 'demo-child-001',
            name: 'කවිශ',
            nickname: 'Kavish',
            age: 5,
            gradeLevel: 'NURSERY',
            preferredLanguage: 'si-LK',
          ),
        ],
      ),
    );
  }

  /// POST /auth/login
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    // Demo mode bypass — works without a running server
    if (email.trim() == _demoEmail && password == _demoPassword) {
      final result = _demoAuthResult();
      await _saveToken(result.accessToken);
      return result;
    }
    final body = {'email': email.trim(), 'password': password};
    final json = await _post('/auth/login', body);
    final result = AuthResult.fromJson(json);
    await _saveToken(result.accessToken);
    return result;
  }

  /// POST /auth/register-parent
  ///
  /// Creates the parent account together with their first child profile, which
  /// the backend does atomically.
  Future<AuthResult> registerParent({
    required String parentName,
    required String email,
    String? phone,
    required String password,
    required String childName,
    String? childNickname,
    int? childAge,
    String gradeLevel = 'NURSERY',
  }) async {
    final body = <String, dynamic>{
      'parentName': parentName.trim(),
      'email': email.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      'password': password,
      'child': <String, dynamic>{
        'name': childName.trim(),
        if (childNickname != null && childNickname.trim().isNotEmpty)
          'nickname': childNickname.trim(),
        if (childAge != null) 'age': childAge,
        'gradeLevel': gradeLevel,
      },
    };
    final json = await _post('/auth/register-parent', body);
    final result = AuthResult.fromJson(json);
    await _saveToken(result.accessToken);
    return result;
  }

  /// GET /auth/me — used to validate a stored token on app start.
  Future<AuthUser?> me() async {
    final token = await readToken();
    if (token == null) return null;

    // Demo mode — return mock user without hitting the server
    if (token == _demoToken) return _demoAuthResult().user;

    try {
      final response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}/auth/me'),
        headers: {..._jsonHeaders, 'Authorization': 'Bearer $token'},
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthUser.fromJson(json['user'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Network error or invalid token — treat as logged out.
    }
    return null;
  }

  // ── Internals ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: _jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AuthException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (_) {
      throw const AuthException(
        'සම්බන්ධ විය නොහැක. ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කරන්න.\n'
        '(Could not reach the server.)',
      );
    }

    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw AuthException(_extractMessage(decoded, response.statusCode));
  }

  /// NestJS errors come back as `{ message: string | string[] }`.
  String _extractMessage(Map<String, dynamic> json, int status) {
    final message = json['message'];
    if (message is String && message.isNotEmpty) return message;
    if (message is List && message.isNotEmpty) {
      return message.map((e) => e.toString()).join('\n');
    }
    return 'Something went wrong (HTTP $status).';
  }
}
