import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../models/math_level_progress.dart';
import '../../models/math_summary.dart';

/// Talks to the NestJS math endpoints (progress + completion) for a child.
class MathService {
  MathService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /math/progress/:childId?track=age_3_4|age_4_5
  Future<List<MathLevelProgress>> fetchProgress(String childId, {String track = 'age_3_4'}) async {
    final json = await _get('/math/progress/$childId?track=$track');
    final list = json as List<dynamic>;
    return list
        .map((e) => MathLevelProgress.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /math/summary/:childId
  Future<MathSummary> fetchSummary(String childId) async {
    final json = await _get('/math/summary/$childId');
    return MathSummary.fromJson(json as Map<String, dynamic>);
  }

  /// POST /math/progress/:childId/complete
  ///
  /// [tries]/[fails]/[durationSeconds] carry the real attempt data so the
  /// parent analytics report reflects wrong attempts and time taken instead of
  /// the old hardcoded 1 / 0 / 0.
  Future<void> completeActivity(
    String childId,
    String activityId, {
    int tries = 1,
    int fails = 0,
    int durationSeconds = 0,
  }) async {
    await _post('/math/progress/$childId/complete', {
      'activityId': activityId,
      'tries': tries,
      'fails': fails,
      'durationSeconds': durationSeconds,
    });
  }

  // ── Internals ────────────────────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _get(String path) async {
    final headers = await _authHeaders();
    final response = await _client
        .get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: headers)
        .timeout(ApiConfig.timeout);
    return _decode(response);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final decoded =
        response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
    if (message is String) throw MathServiceException(message);
    if (message is List) {
      throw MathServiceException(message.map((e) => e.toString()).join('\n'));
    }
    throw MathServiceException('Something went wrong (HTTP ${response.statusCode}).');
  }
}

class MathServiceException implements Exception {
  const MathServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}
