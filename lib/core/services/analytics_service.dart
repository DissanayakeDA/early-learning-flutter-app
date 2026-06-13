import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/mission_record.dart';
import '../../features/auth/data/models/auth_models.dart';
import '../../features/auth/data/services/auth_service.dart';
import 'storage_service.dart';

/// Pushes locally-recorded play sessions to the analytics API and fetches the
/// parent-facing report. Offline-first: sync failures are swallowed and the
/// unsynced records simply retry next time (the server side is idempotent on
/// [MissionRecord.clientRecordId], so retries never double-count).
class AnalyticsService {
  AnalyticsService({
    required StorageService storage,
    required AuthService auth,
    http.Client? client,
  })  : _storage = storage,
        _auth = auth,
        _client = client ?? http.Client();

  final StorageService _storage;
  final AuthService _auth;
  final http.Client _client;

  // ── Sync ───────────────────────────────────────────────────────────────────

  /// Send every unsynced record to the backend and mark the accepted ones synced.
  /// Returns the number of records confirmed by the server (0 on any failure).
  Future<int> syncPendingAttempts(String childId) async {
    final pending = await _storage.getUnsyncedRecords();
    if (pending.isEmpty) return 0;

    final attempts = pending.map(_toAttemptJson).toList();

    final Map<String, dynamic> json;
    try {
      json = await _send(
        'POST',
        '/analytics/attempts/$childId/sync',
        body: {'attempts': attempts},
      );
    } catch (_) {
      // Network/server error — leave records unsynced so they retry later.
      return 0;
    }

    final accepted = (json['acceptedClientRecordIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();

    var marked = 0;
    for (final record in pending) {
      if (accepted.contains(record.clientRecordId)) {
        record.isSynced = true;
        await _storage.saveMissionRecord(record);
        marked++;
      }
    }
    return marked;
  }

  Map<String, dynamic> _toAttemptJson(MissionRecord r) => {
        'clientRecordId': r.clientRecordId,
        'domain': r.domain,
        'activitySlug': r.missionId,
        'activityTitle': r.missionId,
        // The contract requires at least one try per recorded session.
        'tries': r.attempts < 1 ? 1 : r.attempts,
        'fails': r.failedAttempts,
        'durationSeconds': r.durationSeconds,
        'points': r.score,
        'passed': r.isCompleted,
        'playedAt': r.lastPlayedAt.toUtc().toIso8601String(),
      };

  // ── Fetch (parent dashboard) ────────────────────────────────────────────────

  /// GET /analytics/children/:childId/summary — headline totals.
  Future<Map<String, dynamic>> fetchSummary(String childId) {
    return _send('GET', '/analytics/children/$childId/summary');
  }

  /// GET /analytics/children/:childId/report — per-domain breakdown + verdicts.
  Future<Map<String, dynamic>> fetchReport(String childId) {
    return _send('GET', '/analytics/children/$childId/report');
  }

  // ── Internals ────────────────────────────────────────────────────────────────

  /// Authenticated request helper mirroring AuthService's networking: bearer
  /// token, shared timeout, and friendly [AuthException]s on failure.
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _auth.readToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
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
    final message = decoded['message'];
    if (message is String && message.isNotEmpty) throw AuthException(message);
    if (message is List && message.isNotEmpty) {
      throw AuthException(message.map((e) => e.toString()).join('\n'));
    }
    throw AuthException('Something went wrong (HTTP ${response.statusCode}).');
  }
}
