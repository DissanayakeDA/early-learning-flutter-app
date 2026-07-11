import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/learning_progress_service.dart';
import '../../auth/data/services/auth_service.dart';

/// The source tag `StoryBookScreen` posts completions under (see
/// `recordLearningCompletion`) — also used here to filter that same child's
/// progress back out on load.
const _storiesSource = 'stories';

const _storiesPrefsKeyPrefix = 'stories_completed';

/// Local cache key is scoped per child so one device with multiple kid
/// profiles never shows one child's "read" badges to another.
String _storiesPrefsKeyFor(String? childId) =>
    childId == null ? _storiesPrefsKeyPrefix : '${_storiesPrefsKeyPrefix}_$childId';

Set<String> _completedStoryIds = {};

/// Whether the currently-loaded child has finished [storyId]. Reflects
/// whatever [loadStoriesProgress] last resolved — call that on screen init
/// before reading this.
bool isStoryCompleted(String storyId) => _completedStoryIds.contains(storyId);

/// Restores which stories the *active child* has finished. Tries the backend
/// first (the source of truth, and what keeps status correct across
/// devices/re-installs), falling back to the last-synced local cache for
/// that same child when offline. Always resets in-memory state first so a
/// previously active child's progress never leaks onto a freshly switched
/// child.
Future<void> loadStoriesProgress() async {
  _completedStoryIds = {};

  final authService = AuthService();
  final childId = await authService.activeChildId();
  if (childId == null) return;

  final prefs = await SharedPreferences.getInstance();
  try {
    final progress = await LearningProgressService(authService: authService)
        .fetchProgress(childId);
    _completedStoryIds = progress
        .where((p) => p.source == _storiesSource && p.completed)
        .map((p) => p.activityId)
        .toSet();
    await prefs.setStringList(
        _storiesPrefsKeyFor(childId), _completedStoryIds.toList());
  } catch (_) {
    _completedStoryIds =
        (prefs.getStringList(_storiesPrefsKeyFor(childId)) ?? const [])
            .toSet();
  }
}

/// Marks [storyId] completed immediately in memory (and the local cache) so
/// the library grid can show the "read" badge without waiting on a re-fetch.
/// Call right after `recordLearningCompletion` reports the finish.
Future<void> markStoryCompletedLocally(String storyId) async {
  if (_completedStoryIds.contains(storyId)) return;
  _completedStoryIds = {..._completedStoryIds, storyId};

  final childId = await AuthService().activeChildId();
  if (childId == null) return;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
      _storiesPrefsKeyFor(childId), _completedStoryIds.toList());
}
