import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/services/learning_progress_service.dart';
import '../../auth/data/services/auth_service.dart';
import '../models/explorer_activity.dart';
import 'little_explorer_data.dart';
import 'seed_diary_observation_model.dart';

/// Thrown on any failed seed-diary request; [message] is friendly enough to
/// show directly to a parent/teacher (mirrors `AuthException`'s contract).
class SeedDiaryException implements Exception {
  const SeedDiaryException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Talks to the NestJS `/explorer/seed-diary` endpoints
/// (`early-learning-api/src/modules/seed-diary`).
class SeedDiaryApiService {
  SeedDiaryApiService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static const _timeoutMessage =
      'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. නැවත උත්සාහ කරන්න.\n'
      '(Server timed out — please try again.)';
  static const _networkMessage =
      'සම්බන්ධ විය නොහැක. ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කරන්න.\n'
      '(Could not reach the server — check your connection.)';

  /// POST /explorer/seed-diary — creates the observation, or updates it in
  /// place when one already exists for the same child+activity+date.
  Future<SeedDiaryObservation> saveObservation(
    SeedDiaryObservation observation,
  ) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('${ApiConfig.baseUrl}/explorer/seed-diary'),
            headers: headers,
            body: jsonEncode(observation.toJson()),
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    return SeedDiaryObservation.fromJson(_decodeOrThrow(response));
  }

  /// GET /explorer/seed-diary/:childId/:activityId — full history, oldest first.
  Future<List<SeedDiaryObservation>> getObservations(
    String childId,
    String activityId,
  ) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(
                '${ApiConfig.baseUrl}/explorer/seed-diary/$childId/$activityId'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    final decoded = _decodeListOrThrow(response);
    return decoded.map(SeedDiaryObservation.fromJson).toList();
  }

  /// GET /explorer/seed-diary/:childId/:activityId/month?year=&month=
  Future<List<SeedDiaryObservation>> getMonthlyObservations(
    String childId,
    String activityId,
    int year,
    int month,
  ) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}/explorer/seed-diary/$childId/$activityId/month'
              '?year=$year&month=$month',
            ),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    final decoded = _decodeListOrThrow(response);
    return decoded.map(SeedDiaryObservation.fromJson).toList();
  }

  /// PATCH /explorer/seed-diary/:observationId
  Future<SeedDiaryObservation> updateObservation(
    String observationId,
    SeedDiaryObservation observation,
  ) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .patch(
            Uri.parse(
                '${ApiConfig.baseUrl}/explorer/seed-diary/$observationId'),
            headers: headers,
            body: jsonEncode(observation.toJson()),
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    return SeedDiaryObservation.fromJson(_decodeOrThrow(response));
  }

  /// DELETE /explorer/seed-diary/:observationId
  Future<void> deleteObservation(String observationId) async {
    final headers = await _authHeaders();
    final http.Response response;
    try {
      response = await _client
          .delete(
            Uri.parse(
                '${ApiConfig.baseUrl}/explorer/seed-diary/$observationId'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    _decodeOrThrow(response);
  }

  /// POST /chat/upload — reuses the app's existing generic file-upload route
  /// so optional photo evidence doesn't need a bespoke backend endpoint.
  Future<String> uploadPhoto(String filePath, String filename) async {
    final token = await _authService.readToken();
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = token != null ? 'Bearer $token' : ''
      ..files.add(await http.MultipartFile.fromPath('file', filePath,
          filename: filename));

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const SeedDiaryException(_timeoutMessage);
    } catch (_) {
      throw const SeedDiaryException(_networkMessage);
    }
    final decoded = _decodeOrThrow(response);
    return decoded['url'] as String;
  }

  Map<String, dynamic> _decodeOrThrow(http.Response response) {
    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    throw SeedDiaryException(_extractMessage(decoded, response.statusCode));
  }

  List<Map<String, dynamic>> _decodeListOrThrow(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : [];
      return (decoded as List).cast<Map<String, dynamic>>();
    }
    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};
    throw SeedDiaryException(_extractMessage(decoded, response.statusCode));
  }

  String _extractMessage(Map<String, dynamic> json, int status) {
    final message = json['message'];
    if (message is String && message.isNotEmpty) return message;
    if (message is List && message.isNotEmpty) {
      return message.map((e) => e.toString()).join('\n');
    }
    return 'Something went wrong (HTTP $status).';
  }
}

/// Flips the "My Seed Diary" activity to completed the first time — and only
/// the first time — an observation is successfully saved to the backend.
/// Opening the intro/instruction/prediction screens must never do this on
/// their own; call this right after a successful `saveObservation`.
Future<void> markSeedDiaryCompletedIfNeeded(
  ExplorerActivity activity,
  BuildContext context,
) async {
  if (activity.isCompleted) return;
  final title = activity.title.of(context);
  activity.isCompleted = true;
  await saveExplorerProgress();
  await recordLearningCompletion(
    source: 'little_explorer',
    gameActivityId: activity.id,
    domainId: LearningDomains.inquiry,
    title: title,
  );
}
