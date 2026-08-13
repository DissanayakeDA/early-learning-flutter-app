import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/learning_progress_service.dart';
import '../models/health_activity.dart';
import '../widgets/healthy_header_bar.dart';
import '../widgets/completion_celebration.dart';
import '../widgets/sequence_game_widget.dart';
import '../widgets/sorting_game_widget.dart';
import '../widgets/scenario_game_widget.dart';
import '../widgets/storybook_game_widget.dart';

class ActivityPlayerScreen extends StatefulWidget {
  final HealthActivity activity;
  final String languageCode;
  final VoidCallback onCompleted;

  const ActivityPlayerScreen({
    required this.activity,
    required this.onCompleted,
    this.languageCode = 'si',
    super.key,
  });

  @override
  State<ActivityPlayerScreen> createState() => _ActivityPlayerScreenState();
}

class _ActivityPlayerScreenState extends State<ActivityPlayerScreen> {
  bool _showCelebration = false;
  bool _isGuideVisible = true;

  /// When the child opened this activity — used to report time spent to the
  /// parent progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.activity.gameType == HealthGameType.storybook) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
    
    // Auto-hide the guide after 6 seconds
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _isGuideVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onGameFinished() {
    setState(() {
      _showCelebration = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget gameWidget;
    switch (widget.activity.gameType) {
      case HealthGameType.sequence:
        gameWidget = SequenceGameWidget(
          gameData: widget.activity.gameData,
          languageCode: widget.languageCode,
          onCompleted: _onGameFinished,
        );
        break;
      case HealthGameType.sorting:
        gameWidget = SortingGameWidget(
          gameData: widget.activity.gameData,
          languageCode: widget.languageCode,
          onCompleted: _onGameFinished,
        );
        break;
      case HealthGameType.scenario:
        gameWidget = ScenarioGameWidget(
          gameData: widget.activity.gameData,
          languageCode: widget.languageCode,
          onCompleted: _onGameFinished,
        );
        break;
      case HealthGameType.storybook:
        gameWidget = StorybookGameWidget(
          activityId: widget.activity.id,
          gameData: widget.activity.gameData,
          languageCode: widget.languageCode,
          onCompleted: _onGameFinished,
        );
        break;
    }

    final String resolvedTitle = widget.languageCode == 'ta' && widget.activity.gameData['tamil'] != null
        ? widget.activity.gameData['tamil']['title'] as String? ?? widget.activity.title
        : widget.languageCode == 'en' && widget.activity.gameData['english'] != null
            ? widget.activity.gameData['english']['title'] as String? ?? widget.activity.title
            : widget.activity.title;

    final String resolvedVoicePrompt = widget.languageCode == 'ta' && widget.activity.gameData['tamil'] != null
        ? widget.activity.gameData['tamil']['voicePrompt'] as String? ?? widget.activity.voicePrompt
        : widget.languageCode == 'en' && widget.activity.gameData['english'] != null
            ? widget.activity.gameData['english']['voicePrompt'] as String? ?? widget.activity.voicePrompt
            : widget.activity.voicePrompt;

    return Scaffold(
      backgroundColor: widget.activity.gameType == HealthGameType.storybook
          ? Colors.black
          : const Color(0xFFF7F4EA),
      body: Stack(
        children: [
          // Game content
          Positioned.fill(
            child: widget.activity.gameType == HealthGameType.storybook
                ? gameWidget
                : SafeArea(
                    bottom: false,
                    child: gameWidget,
                  ),
          ),
          
          // Floating Back Button
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.5),
                  child: const BackButton(),
                ),
              ),
            ),
          ),

          // Voice Prompt Guide Avatar Card
          if (_isGuideVisible)
            SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, left: 60, right: 60),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Avatar Character
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0F2F1),
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            '🐰',
                            style: TextStyle(fontSize: 32),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Speech Bubble
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Text(
                              resolvedVoicePrompt,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D8B6F),
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                          onPressed: () {
                            setState(() {
                              _isGuideVisible = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          if (_showCelebration)
            Positioned.fill(
              child: CompletionCelebration(
                onNext: () {
                  widget.activity.isCompleted = true;
                  // Sync to the teacher dashboard (Health, Safety & Self-Care).
                  recordLearningCompletion(
                    source: 'healthy_me',
                    gameActivityId: widget.activity.id,
                    domainId: LearningDomains.healthSafety,
                    title: widget.activity.title,
                    durationSeconds:
                        DateTime.now().difference(_startedAt).inSeconds,
                  );
                  widget.onCompleted();
                  Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}
