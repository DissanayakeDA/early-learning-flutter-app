import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../../features/auth/data/services/auth_service.dart';

/// Posts feature-game activity completions to the generic `/activities`
/// backend so the teacher dashboard can analyse every learning domain — not
/// just math and SEL, which keep their own endpoints.
///
/// A "tracked activity" is identified by a namespaced [slug]
/// (`${source}:${gameActivityId}`) and carries the BrightSteps global
/// [domainId] it rolls up into (see `curriculum.catalog.ts`). The backend
/// auto-registers the activity if it wasn't seeded, so games can add new
/// activities without a backend change.
class LearningProgressService {
  LearningProgressService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// POST /activities/progress/:childId/complete
  Future<void> completeActivity(
    String childId, {
    required String slug,
    required String domainId,
    required String title,
    int score = 1,
    int? durationSeconds,
  }) async {
    final token = await _authService.readToken();
    await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}/activities/progress/$childId/complete'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'slug': slug,
            'domainId': domainId,
            'title': title,
            'score': score,
            if (durationSeconds != null) 'durationSeconds': durationSeconds,
          }),
        )
        .timeout(ApiConfig.timeout);
  }
}

/// Fire-and-forget: record that the active child completed a tracked activity.
///
/// Resolves the active child id itself and swallows any error — progress sync
/// must never disrupt a child's celebration or game flow (same contract as the
/// SEL/math completion calls). [source] + [gameActivityId] form the slug.
Future<void> recordLearningCompletion({
  required String source,
  required String gameActivityId,
  required String domainId,
  required String title,
  int score = 1,
  int? durationSeconds,
  AuthService? authService,
  LearningProgressService? service,
}) async {
  final auth = authService ?? AuthService();
  final svc = service ?? LearningProgressService(authService: auth);
  try {
    final childId = await auth.activeChildId();
    if (childId == null) return;
    await svc.completeActivity(
      childId,
      slug: '$source:$gameActivityId',
      domainId: domainId,
      title: title,
      score: score,
      durationSeconds: durationSeconds,
    );
  } catch (_) {
    // Ignore — a sync failure must not affect gameplay.
  }
}

/// BrightSteps global-domain ids, mirrored from the backend
/// `curriculum.catalog.ts` so feature games can tag their completions.
class LearningDomains {
  static const communicationLanguage = 'communication-language';
  static const literacy = 'literacy';
  static const numeracy = 'numeracy';
  static const physicalFineMotor = 'physical-fine-motor';
  static const healthSafety = 'health-safety';
  static const psed = 'psed';
  static const understandingWorld = 'understanding-world';
  static const creativity = 'creativity';
  static const inquiry = 'inquiry';
}
