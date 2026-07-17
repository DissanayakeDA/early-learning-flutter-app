import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';
import '../models/attendance_models.dart';

/// Talks to the NestJS `/attendance/*` endpoints that back the teacher's
/// attendance register and per-child insight graphs. Mirrors the auth/error
/// handling used by the other feature services (e.g. TeacherAnalysisService).
class AttendanceService {
  AttendanceService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /attendance/roster?date=YYYY-MM-DD — the register for one day.
  Future<DayRoster> fetchRoster(String date) async {
    final json = await _send('GET', '/attendance/roster?date=$date');
    return DayRoster.fromJson(json as Map<String, dynamic>);
  }

  /// POST /attendance/mark — bulk-save one day's marks; returns the fresh roster.
  /// [statusByChild] maps childId → 'PRESENT' | 'ABSENT' | 'LATE'.
  Future<DayRoster> markDay(String date, Map<String, String> statusByChild) async {
    final json = await _send('POST', '/attendance/mark', body: {
      'date': date,
      'records': [
        for (final entry in statusByChild.entries)
          {'childId': entry.key, 'status': entry.value},
      ],
    });
    return DayRoster.fromJson(json as Map<String, dynamic>);
  }

  /// GET /attendance/students/:childId/insights?days=N — the insight series.
  Future<ChildInsights> fetchInsights(String childId, {int days = 84}) async {
    final json =
        await _send('GET', '/attendance/students/$childId/insights?days=$days');
    return ChildInsights.fromJson(json as Map<String, dynamic>);
  }

  // ── Internals ──────────────────────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _send(String method, String path,
      {Map<String, dynamic>? body}) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final http.Response response;
    try {
      response = method == 'POST'
          ? await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(ApiConfig.timeout)
          : await _client.get(uri, headers: headers).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AttendanceException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (_) {
      throw const AttendanceException(
        'සම්බන්ධ විය නොහැක. ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කරන්න.\n'
        '(Could not reach the server.)',
      );
    }
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
    if (message is String) throw AttendanceException(message);
    if (message is List) {
      throw AttendanceException(message.map((e) => e.toString()).join('\n'));
    }
    throw AttendanceException(
        'Something went wrong (HTTP ${response.statusCode}).');
  }
}

class AttendanceException implements Exception {
  const AttendanceException(this.message);
  final String message;

  @override
  String toString() => message;
}
