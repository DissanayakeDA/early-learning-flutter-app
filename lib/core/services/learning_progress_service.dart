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

  /// GET /activities/progress/:childId — every tracked activity this child
  /// has engaged with (any source/domain), newest-completed first. Used to
  /// restore per-child "completed" state in a feature's own UI (map/library
  /// screens) — the completion POST alone only feeds the teacher dashboard.
  Future<List<TrackedActivityProgress>> fetchProgress(String childId) async {
    final token = await _authService.readToken();
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/activities/progress/$childId'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw LearningProgressServiceException(
          'Could not load progress (HTTP ${response.statusCode}).');
    }
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) =>
            TrackedActivityProgress.fromJson(e as Map<String, dynamic>))
        .toList();
  }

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

/// One tracked activity's completion state for a child, as returned by
/// `GET /activities/progress/:childId`.
class TrackedActivityProgress {
  const TrackedActivityProgress({
    required this.slug,
    required this.title,
    required this.domainId,
    required this.source,
    required this.completed,
    required this.score,
    this.completedAt,
  });

  final String slug;
  final String title;
  final String domainId;
  final String source;
  final bool completed;
  final int score;
  final DateTime? completedAt;

  /// The part of [slug] after the `source:` prefix — i.e. the game's own
  /// activity id, as passed to [recordLearningCompletion]'s `gameActivityId`.
  String get activityId {
    final i = slug.indexOf(':');
    return i < 0 ? slug : slug.substring(i + 1);
  }

  factory TrackedActivityProgress.fromJson(Map<String, dynamic> json) {
    final completedAt = json['completedAt'] as String?;
    return TrackedActivityProgress(
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      domainId: json['domainId'] as String? ?? '',
      source: json['source'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
      score: (json['score'] as num?)?.toInt() ?? 0,
      completedAt:
          completedAt != null ? DateTime.tryParse(completedAt) : null,
    );
  }
}

class LearningProgressServiceException implements Exception {
  const LearningProgressServiceException(this.message);
  final String message;

  @override
  String toString() => message;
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
