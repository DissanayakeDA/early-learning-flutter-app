import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../models/sel_progress.dart';
import '../../models/sel_summary.dart';

/// Talks to the NestJS SEL endpoints (heart points summary + completion) for a child.
class SelService {
  SelService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /sel/summary/:childId
  Future<SelSummary> fetchSummary(String childId) async {
    final json = await _get('/sel/summary/$childId');
    return SelSummary.fromJson(json as Map<String, dynamic>);
  }

  /// GET /sel/progress/:childId
  Future<List<SelActivityProgress>> fetchProgress(String childId) async {
    final json = await _get('/sel/progress/$childId');
    return (json as List<dynamic>)
        .map((e) => SelActivityProgress.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /sel/progress/:childId/complete
  ///
  /// Returns `true` if this is the first time the activity has been
  /// completed (i.e. heart points were newly awarded).
  Future<bool> completeActivity(
    String childId,
    String activityId, {
    int? durationSeconds,
  }) async {
    final json = await _post('/sel/progress/$childId/complete', {
      'activityId': activityId,
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
    });
    final wasAlreadyCompleted =
        (json as Map<String, dynamic>)['wasAlreadyCompleted'] as bool? ?? false;
    return !wasAlreadyCompleted;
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
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
    if (message is String) throw SelServiceException(message);
    if (message is List) {
      throw SelServiceException(message.map((e) => e.toString()).join('\n'));
    }
    throw SelServiceException(
        'Something went wrong (HTTP ${response.statusCode}).');
  }
}

class SelServiceException implements Exception {
  const SelServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}
