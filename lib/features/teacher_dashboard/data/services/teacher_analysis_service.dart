import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';
import '../models/analysis_models.dart';

/// Talks to the NestJS curriculum + analytics endpoints that back the teacher
/// dashboard's student-analysis view. Mirrors the auth/error handling used by
/// the other feature services (e.g. MathService).
class TeacherAnalysisService {
  TeacherAnalysisService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /curriculum/frameworks — the framework switcher options.
  Future<List<Framework>> fetchFrameworks() async {
    final json = await _get('/curriculum/frameworks');
    final raw = (json as Map<String, dynamic>)['frameworks'] as List<dynamic>?;
    return (raw ?? const [])
        .map((e) => Framework.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /analytics/students — children enrolled at the teacher's institute.
  Future<List<StudentSummary>> fetchStudents() async {
    final json = await _get('/analytics/students');
    final raw = (json as Map<String, dynamic>)['students'] as List<dynamic>?;
    return (raw ?? const [])
        .map((e) => StudentSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /analytics/students/:childId/analysis?framework=...
  Future<ChildAnalysis> fetchAnalysis(
    String childId, {
    String framework = 'global',
  }) async {
    final json = await _get(
      '/analytics/students/$childId/analysis?framework=$framework',
    );
    return ChildAnalysis.fromJson(json as Map<String, dynamic>);
  }

  // ── Internals ──────────────────────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _get(String path) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: headers)
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const AnalysisException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (_) {
      throw const AnalysisException(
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
    if (message is String) throw AnalysisException(message);
    if (message is List) {
      throw AnalysisException(message.map((e) => e.toString()).join('\n'));
    }
    throw AnalysisException(
        'Something went wrong (HTTP ${response.statusCode}).');
  }
}

class AnalysisException implements Exception {
  const AnalysisException(this.message);
  final String message;

  @override
  String toString() => message;
}
