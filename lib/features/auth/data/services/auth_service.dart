import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/api_config.dart';
import '../models/auth_models.dart';

/// Talks to the NestJS auth endpoints and persists the session token locally.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _tokenKey = 'auth.accessToken';
  static const _userKey = 'auth.user';

  /// Prefs key holding the id of the child the app is currently acting for.
  /// Exposed so other features (e.g. screen-time) can read the active child
  /// without duplicating the literal.
  static const activeChildIdPrefsKey = 'auth.activeChildId';
  static const _activeChildKey = activeChildIdPrefsKey;

  /// Prefs key caching the signed-in account's email, so flows that run while
  /// the app is locked (the screen-time PIN recovery) can prefill it.
  static const accountEmailPrefsKey = 'screentime.account.email';

  static AuthUser? _cachedUser;
  static String? _cachedChildId;
  static DateTime? _cacheTime;
  static const _cacheTtl = Duration(minutes: 2);

  static bool get _cacheValid =>
      _cacheTime != null && DateTime.now().difference(_cacheTime!) < _cacheTtl;

  static void clearCache() {
    _cachedUser = null;
    _cachedChildId = null;
    _cacheTime = null;
  }

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
      };

  Future<Map<String, String>> _authHeaders() async {
    final token = await readToken();
    return {
      ..._jsonHeaders,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Session persistence ──────────────────────────────────────────────────

  static SharedPreferences? _prefs;
  static Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<String?> readToken() async {
    final prefs = await _getPrefs();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await _getPrefs();
    await prefs.setString(_tokenKey, token);
  }

  Future<AuthUser?> _readSavedUser() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await prefs.remove(_userKey);
      return null;
    }
  }

  Future<void> _saveUser(AuthUser user) async {
    final prefs = await _getPrefs();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    _cachedUser = user;
    _cacheTime = DateTime.now();
  }

  Future<String?> readActiveChildId() async {
    final prefs = await _getPrefs();
    return prefs.getString(_activeChildKey);
  }

  Future<void> _saveActiveChildId(String? childId) async {
    final prefs = await _getPrefs();
    if (childId == null) {
      await prefs.remove(_activeChildKey);
    } else {
      await prefs.setString(_activeChildKey, childId);
    }
  }

  /// Cache the account email locally so the screen-time PIN-recovery form can
  /// prefill it (recovery itself still verifies the password against the server).
  Future<void> _cacheAccountEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accountEmailPrefsKey, email);
  }

  Future<void> logout() async {
    clearCache();
    final prefs = await _getPrefs();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_activeChildKey);
    // Screen-time settings (parent PIN, per-child limits and meters) belong to
    // the account that set them. Left behind, the next sign-in inherits a PIN
    // it never created and gets locked out on the first limit hit.
    for (final key in prefs
        .getKeys()
        .where((k) => k.startsWith('screentime.'))
        .toList()) {
      await prefs.remove(key);
    }
  }

  // ── Endpoints ────────────────────────────────────────────────────────────

  // ── Demo mode ────────────────────────────────────────────────────────────
  static const _demoEmail = 'parent@example.com';
  static const _demoPassword = 'Password123';
  static const _demoToken = 'demo-offline-token-12345';

  static AuthResult _demoAuthResult() {
    return const AuthResult(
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
            gender: 'boy',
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
      await _saveUser(result.user);
      await _cacheAccountEmail(result.user.email);
      return result;
    }
    final body = {'email': email.trim(), 'password': password};
    final Map<String, dynamic> json;
    try {
      json = await _post('/auth/login', body);
    } on EmailNotConfirmedException catch (e) {
      // _post can't see the submitted email; attach it so the UI can route to
      // the confirm-code screen and prefill / resend.
      throw EmailNotConfirmedException(email.trim(), e.message);
    }
    final result = AuthResult.fromJson(json);
    await _saveToken(result.accessToken);
    await _saveUser(result.user);
    await _cacheAccountEmail(result.user.email);
    await _seedActiveChild(result.user);
    return result;
  }

  /// Point the active child at the account's first profile on a fresh sign-in,
  /// unless a previously chosen child still belongs to the account.
  Future<void> _seedActiveChild(AuthUser user) async {
    if (user.children.isEmpty) {
      await _saveActiveChildId(null);
      return;
    }
    final stored = await readActiveChildId();
    final keep = stored != null && user.children.any((c) => c.id == stored);
    if (!keep) {
      await _saveActiveChildId(user.children.first.id);
    }
  }

  /// POST /auth/register-parent
  ///
  /// Creates the parent account (in Cognito) together with their first child
  /// profile and signs straight in — the account is created already verified, so
  /// there is no email-confirmation step. Persists the returned session like
  /// [login].
  Future<AuthResult> registerParent({
    required String parentName,
    required String email,
    String? phone,
    required String password,
    required String childName,
    String? childNickname,
    required String childGender,
    int? childAge,
    String gradeLevel = 'NURSERY',
    String? instituteId,
    String? studentId,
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
        'gender': childGender,
        if (childAge != null) 'age': childAge,
        'gradeLevel': gradeLevel,
        if (instituteId != null) 'instituteId': instituteId,
        // Only sent when linking an institute — proves the child is enrolled.
        if (instituteId != null &&
            studentId != null &&
            studentId.trim().isNotEmpty)
          'studentId': studentId.trim(),
      },
    };
    final json = await _post('/auth/register-parent', body);
    final result = AuthResult.fromJson(json);
    await _saveToken(result.accessToken);
    await _saveUser(result.user);
    await _cacheAccountEmail(result.user.email);
    await _seedActiveChild(result.user);
    return result;
  }

  /// POST /auth/confirm — verify the emailed code and sign in. Returns the live
  /// session (token persisted) just like [login].
  Future<AuthResult> confirmRegistration({
    required String email,
    required String code,
  }) async {
    final json = await _post(
      '/auth/confirm',
      {'email': email.trim(), 'code': code.trim()},
    );
    final result = AuthResult.fromJson(json);
    await _saveToken(result.accessToken);
    await _saveUser(result.user);
    await _cacheAccountEmail(result.user.email);
    await _seedActiveChild(result.user);
    return result;
  }

  /// POST /auth/resend-code — re-send the sign-up verification code.
  Future<void> resendCode(String email) async {
    await _post('/auth/resend-code', {'email': email.trim()});
  }

  /// POST /auth/forgot-password — ask Cognito to email a reset code.
  Future<void> forgotPassword(String email) async {
    await _post('/auth/forgot-password', {'email': email.trim()});
  }

  /// POST /auth/reset-password — complete the reset with the emailed code.
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _post('/auth/reset-password', {
      'email': email.trim(),
      'code': code.trim(),
      'newPassword': newPassword,
    });
  }

  /// Verifies the account login [password] against the server **without**
  /// touching the saved session token. Used by the screen-time lock's
  /// "forgot PIN" recovery so confirming identity does not disrupt the current
  /// (possibly child-scoped) token. Returns true when the credentials are valid.
  Future<bool> verifyPassword({
    required String email,
    required String password,
  }) async {
    if (email.trim() == _demoEmail && password == _demoPassword) {
      // Only the demo session itself may use the demo credentials — accepted
      // unconditionally they'd be a published master key for every family's
      // screen-time lock.
      return await readToken() == _demoToken;
    }
    try {
      await _post('/auth/login', {'email': email.trim(), 'password': password});
      return true;
    } on AuthException {
      return false;
    }
  }

  /// DELETE /auth/me — permanently delete the signed-in account. Requires the
  /// account [password] for re-confirmation; on success the local session is
  /// cleared since the account (and its token) no longer exists.
  Future<void> deleteAccount(String password) async {
    final token = await readToken();
    // The demo session has no server-side account — just drop it locally.
    if (token == _demoToken) {
      await logout();
      return;
    }
    await _send('DELETE', '/auth/me', body: {'password': password});
    await logout();
  }

  /// GET /auth/me — used to validate a stored token on app start.
  Future<AuthUser?> me() async {
    if (_cacheValid && _cachedUser != null) return _cachedUser;

    final token = await readToken();
    if (token == null) return null;

    if (token == _demoToken) {
      _cachedUser = _demoAuthResult().user;
      _cacheTime = DateTime.now();
      return _cachedUser;
    }

    try {
      final response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}/auth/me'),
        headers: {..._jsonHeaders, 'Authorization': 'Bearer $token'},
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        await _saveUser(
            AuthUser.fromJson(json['user'] as Map<String, dynamic>));
        return _cachedUser;
      }
    } catch (_) {}

    final saved = await _readSavedUser();
    if (saved != null) {
      _cachedUser = saved;
      _cacheTime = DateTime.now();
    }
    return saved;
  }

  // ── Children (multi-child management) ────────────────────────────────────

  /// The id of the child the app should currently act for: the stored choice
  /// if it still belongs to the account, otherwise the account's first child.
  /// Returns null when the account has no children. Pass [user] to avoid an
  /// extra `/auth/me` round-trip when the caller already has it.
  Future<String?> activeChildId([AuthUser? user]) async {
    if (_cacheValid && _cachedChildId != null) return _cachedChildId;
    user ??= await me();
    if (user == null || user.children.isEmpty) return null;
    final stored = await readActiveChildId();
    if (stored != null && user.children.any((c) => c.id == stored)) {
      _cachedChildId = stored;
      return stored;
    }
    _cachedChildId = user.children.first.id;
    return _cachedChildId;
  }

  /// The resolved active [ChildProfile], or null when there are no children.
  Future<ChildProfile?> activeChild([AuthUser? user]) async {
    user ??= await me();
    if (user == null || user.children.isEmpty) return null;
    final id = await activeChildId(user);
    return user.children.firstWhere(
      (c) => c.id == id,
      orElse: () => user!.children.first,
    );
  }

  /// POST /children — add another child to the signed-in parent.
  ///
  /// When [instituteId] is set, [studentId] is required: the backend verifies it
  /// against the institute's uploaded roster and rejects unknown IDs.
  Future<ChildProfile> addChild({
    required String name,
    String? nickname,
    required String gender,
    int? age,
    String gradeLevel = 'NURSERY',
    String? instituteId,
    String? studentId,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      if (nickname != null && nickname.trim().isNotEmpty)
        'nickname': nickname.trim(),
      'gender': gender,
      if (age != null) 'age': age,
      'gradeLevel': gradeLevel,
      if (instituteId != null) 'instituteId': instituteId,
      if (instituteId != null &&
          studentId != null &&
          studentId.trim().isNotEmpty)
        'studentId': studentId.trim(),
    };
    final json = await _send('POST', '/children', body: body);
    return ChildProfile.fromJson(json['child'] as Map<String, dynamic>);
  }

  /// POST /children/:id/switch — make [childId] the active child. The backend
  /// mints a fresh token scoped to it, which we persist along with the choice.
  Future<ChildProfile> switchChild(String childId) async {
    final json = await _send('POST', '/children/$childId/switch');
    final token = json['accessToken'] as String?;
    if (token != null) await _saveToken(token);
    await _saveActiveChildId(childId);
    return ChildProfile.fromJson(json['activeChild'] as Map<String, dynamic>);
  }

  /// DELETE /children/:id — remove a child. Clears the active choice when the
  /// removed child was the active one so it falls back to the first remaining.
  Future<void> deleteChild(String childId) async {
    await _send('DELETE', '/children/$childId');
    if (await readActiveChildId() == childId) {
      await _saveActiveChildId(null);
    }
  }

  // ── Institutes ───────────────────────────────────────────────────────────

  /// GET /institutes — list institutes a parent can link a child to.
  Future<List<Institute>> listInstitutes() async {
    final json = await _send('GET', '/institutes');
    final raw = json['institutes'] as List<dynamic>? ?? const [];
    return raw
        .map((e) => Institute.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /institutes — super admin onboards an institute together with its
  /// first INSTITUTE_ADMIN login. The admin then signs in to add teachers and
  /// upload the student roster.
  Future<Institute> createInstitute({
    required String name,
    required String adminName,
    required String adminEmail,
    String? adminPhone,
    required String adminPassword,
  }) async {
    final json = await _send('POST', '/institutes', body: {
      'name': name.trim(),
      'adminName': adminName.trim(),
      'adminEmail': adminEmail.trim(),
      if (adminPhone != null && adminPhone.trim().isNotEmpty)
        'adminPhone': adminPhone.trim(),
      'adminPassword': adminPassword,
    });
    return Institute.fromJson(json['institute'] as Map<String, dynamic>);
  }

  // ── Teachers (institute admin) ───────────────────────────────────────────

  /// POST /teachers — institute admin onboards a teacher for their own
  /// institute (the institute is taken from the signed-in admin).
  Future<Teacher> createTeacher({
    required String name,
    required String email,
    required String phone,
    required int maxChildren,
    required String password,
  }) async {
    final json = await _send('POST', '/teachers', body: {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'maxChildren': maxChildren,
      'password': password,
    });
    return Teacher.fromJson(json['teacher'] as Map<String, dynamic>);
  }

  /// GET /teachers — institute admin lists the teachers of their institute.
  Future<List<Teacher>> listTeachers() async {
    final json = await _send('GET', '/teachers');
    final raw = json['teachers'] as List<dynamic>? ?? const [];
    return raw.map((e) => Teacher.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Teacher (self) ───────────────────────────────────────────────────────

  /// GET /teachers/me — the signed-in teacher's profile.
  Future<Teacher> teacherMe() async {
    final json = await _send('GET', '/teachers/me');
    return Teacher.fromJson(json['teacher'] as Map<String, dynamic>);
  }

  /// PATCH /teachers/me — teacher updates the number of children they manage.
  Future<Teacher> updateTeacherChildren(int maxChildren) async {
    final json = await _send('PATCH', '/teachers/me',
        body: {'maxChildren': maxChildren});
    return Teacher.fromJson(json['teacher'] as Map<String, dynamic>);
  }

  // ── Student roster (teacher) ─────────────────────────────────────────────

  /// POST /students/upload — teacher uploads the enrolment spreadsheet
  /// (`.xlsx`/`.csv`) for their institute, replacing the existing roster.
  /// Returns the number of students imported.
  Future<int> uploadStudentRoster({
    required List<int> bytes,
    required String filename,
  }) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/students/upload');
    final request = http.MultipartRequest('POST', uri)
      // Keep the bearer token; let http set the multipart Content-Type itself.
      ..headers['Authorization'] = headers['Authorization'] ?? ''
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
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
      return (decoded['count'] as num?)?.toInt() ?? 0;
    }
    throw AuthException(_extractMessage(decoded, response.statusCode));
  }

  /// GET /students — teacher lists the current roster for their institute.
  Future<List<RosterStudent>> listStudents() async {
    final json = await _send('GET', '/students');
    final raw = json['students'] as List<dynamic>? ?? const [];
    return raw
        .map((e) => RosterStudent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AuthUser> updateProfileImage(String profileImageUrl) async {
    final json = await _send('POST', '/chat/profile-image',
        body: {'profileImageUrl': profileImageUrl});
    final updated = AuthUser.fromJson(json);
    await _saveUser(updated);
    return updated;
  }

  // ── Internals ────────────────────────────────────────────────────────────

  /// Authenticated request helper for the children endpoints. Mirrors [_post]'s
  /// error handling so callers get friendly [AuthException]s.
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final encoded = body == null ? null : jsonEncode(body);

    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (encoded != null) request.body = encoded;
      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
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

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final http.Response response;
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$path');
      if (kDebugMode) {
        debugPrint('AUTH_DEBUG: POST $uri');
      }
      response = await _client
          .post(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AuthException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (e) {
      // ignore: avoid_print
      print('AUTH_DEBUG: _post error for $path: $e');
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

    throw _errorFor(decoded, response.statusCode);
  }

  /// Builds the right exception from an error body, special-casing the
  /// `EMAIL_NOT_CONFIRMED` code the login endpoint returns so callers can route
  /// to the confirm-code screen. (Email is filled in by [login].)
  AuthException _errorFor(Map<String, dynamic> json, int status) {
    final message = _extractMessage(json, status);
    if (json['code'] == 'EMAIL_NOT_CONFIRMED') {
      return EmailNotConfirmedException('', message);
    }
    return AuthException(message);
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
