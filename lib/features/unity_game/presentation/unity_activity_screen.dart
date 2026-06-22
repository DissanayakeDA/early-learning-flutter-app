import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_embed_unity/flutter_embed_unity.dart';

import '../../../core/services/learning_progress_service.dart';

/// Hosts the embedded "Toy Adventure" 3D Unity game — the `UNITY_MODULE`
/// activity runtime type.
///
/// The Unity project lives at `unity/toy_adventure_unity` and is exported as a
/// library into `android/unityLibrary` (via `flutter_embed_unity`, which is
/// built for Unity 6 + AGP 8). When the child collects every toy, the game's
/// `ToyManager.TriggerVictory()` calls `SendToFlutter.Send(...)`; the message
/// arrives in [_onMessageFromUnity] and we forward it to
/// [recordLearningCompletion] so the teacher/parent dashboards register the
/// play — the same contract the other feature games use.
class UnityActivityScreen extends StatefulWidget {
  const UnityActivityScreen({
    this.activityId = 'toy_adventure',
    this.domainId = LearningDomains.creativity,
    this.title = 'සෙල්ලම් බඩු වික්‍රමය', // "Toy Adventure" — Sinhala-first
    super.key,
  });

  /// Slug becomes `unity:<activityId>` in progress tracking.
  final String activityId;

  /// BrightSteps global domain this game rolls up into on the dashboards.
  final String domainId;

  /// Human-facing title stored with the completion.
  final String title;

  @override
  State<UnityActivityScreen> createState() => _UnityActivityScreenState();
}

class _UnityActivityScreenState extends State<UnityActivityScreen> {
  /// When the child opened the game — reported as time-spent on completion.
  final DateTime _startedAt = DateTime.now();

  /// Guards against double-recording if Unity emits the event more than once.
  bool _completionRecorded = false;

  /// Messages from Unity arrive as plain strings (`SendToFlutter.Send`).
  /// `ToyManager` sends `{"event":"complete","toys":N}` once all toys are
  /// collected; any other string (e.g. a future "scene_loaded") is ignored.
  void _onMessageFromUnity(String message) {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(message) as Map<String, dynamic>;
    } catch (_) {
      return; // Not a JSON completion event — ignore.
    }

    if (data['event'] == 'complete' && !_completionRecorded) {
      _completionRecorded = true;
      // Fire-and-forget; a sync failure must never disrupt the child's victory.
      recordLearningCompletion(
        source: 'unity',
        gameActivityId: widget.activityId,
        domainId: widget.domainId,
        title: widget.title,
        score: (data['toys'] as num?)?.toInt() ?? 1,
        durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Unity renders here. Only one EmbedUnity may exist per route.
          Positioned.fill(
            child: EmbedUnity(onMessageFromUnity: _onMessageFromUnity),
          ),
          // Exit affordance so a child/parent can leave the game.
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Material(
                  color: Colors.black45,
                  shape: const CircleBorder(),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
