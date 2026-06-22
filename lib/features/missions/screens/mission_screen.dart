import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/models/mission_model.dart';
import '../../../core/services/learning_progress_service.dart';
import '../../themes/data/theme_learning_mapping.dart';
import '../widgets/listening_mission_widget.dart';
import '../widgets/finding_mission_widget.dart';
import '../widgets/sorting_mission_widget.dart';
import '../widgets/counting_mission_widget.dart';
import '../widgets/drawing_mission_widget.dart';
import '../widgets/memory_mission_widget.dart';
import '../widgets/pattern_mission_widget.dart';
import '../widgets/shadow_mission_widget.dart';
import '../widgets/size_mission_widget.dart';
import '../widgets/sharing_mission_widget.dart';
import '../../themes/presentation/widgets/fairy_instruction.dart';

class MissionScreen extends StatefulWidget {
  final MissionModel mission;
  
  const MissionScreen({super.key, required this.mission});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  double _progress = 0.0;
  bool _completionSynced = false;
  final GlobalKey<FairyInstructionState> _fairyKey = GlobalKey<FairyInstructionState>();

  String? _getInstructionAudio() {
    switch (widget.mission.activityType) {
      case 'counting_game':
        if (widget.mission.themeId == 'THEME_SCHOOL') {
          return 'audio/fairy_count_school.mp3';
        }
        if (widget.mission.themeId == 'THEME_VILLAGE') {
          return 'audio/fairy_count_village.mp3';
        }
        if (widget.mission.themeId == 'THEME_MARKET') {
          return 'audio/fairy_count_market.mp3';
        }
        return 'audio/fairy_count_mission.mp3';
      case 'sorting_game':
        if (widget.mission.themeId == 'THEME_SCHOOL') {
          return 'audio/fairy_sort_school.mp3';
        }
        if (widget.mission.themeId == 'THEME_VILLAGE') {
          return 'audio/fairy_sort_village.mp3';
        }
        if (widget.mission.themeId == 'THEME_MARKET') {
          return 'audio/fairy_sort_market.mp3';
        }
        return 'audio/fairy_sort_home.mp3'; // Default sorting instruction (only for Home)
      case 'listening_game':
        if (widget.mission.themeId == 'THEME_VILLAGE') {
          return 'audio/fairy_listen_village.mp3';
        }
        if (widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_MARKET') {
          return 'audio/fairy_listen_mission.mp3';
        }
        return 'audio/fairy_listen_home.mp3';
      case 'finding_game':
        if (widget.mission.themeId == 'THEME_SCHOOL' || widget.mission.themeId == 'THEME_VILLAGE' || widget.mission.themeId == 'THEME_MARKET') {
          return 'audio/fairy_finding_mission.mp3';
        }
        return 'audio/fairy_find_home_start.mp3';
      case 'drawing_game':
        if (widget.mission.themeId == 'THEME_SCHOOL') {
          return 'audio/fairy_draw_school.mp3';
        }
        if (widget.mission.themeId == 'THEME_VILLAGE') {
          return 'audio/fairy_draw_village.mp3';
        }
        if (widget.mission.themeId == 'THEME_MARKET') {
          return 'audio/fairy_draw_market.mp3';
        }
        return 'audio/fairy_draw_home.mp3';
      case 'memory_game':
        return 'audio/fairy_lets_play.mp3';
      case 'pattern_game':
        return 'audio/fairy_lets_play.mp3';
      case 'shadow_game':
        return 'audio/fairy_lets_play.mp3';
      case 'size_game':
        return 'audio/fairy_lets_play.mp3';
      case 'sharing_game':
        return 'audio/fairy_lets_play.mp3';
      default:
        return 'audio/fairy_welcome_map.mp3';
    }
  }

  void _onProgressUpdated(double progress) {
    setState(() {
      _progress = progress;
    });
    // Removed auto-complete logic so individual missions can show their own popups

    // A full progress bar means the mission is finished — mirror it once to the
    // teacher/parent dashboard under the activity's domain. Fire-and-forget:
    // the helper resolves the active child and swallows errors, so a sync
    // failure never disrupts the child's celebration.
    if (progress >= 1.0 && !_completionSynced) {
      _completionSynced = true;
      recordLearningCompletion(
        source: 'missions',
        gameActivityId:
            '${widget.mission.themeId}_${widget.mission.activityType}',
        domainId: domainForMissionType(widget.mission.activityType),
        title: titleForMissionType(widget.mission.activityType),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9), // Light, friendly green background
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with Progress
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.deepOrange, size: 30),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade200, width: 2),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: _progress),
                          duration: const Duration(milliseconds: 500),
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber.shade400), // Golden color
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _progress >= 1.0 ? 1.0 : 0.0),
                    duration: const Duration(milliseconds: 1000),
                    builder: (context, value, child) {
                      // value goes from 0.0 to 1.0 when progress completes.
                      // math.sin(value * math.pi) goes from 0 -> 1 -> 0.
                      final scale = 1.0 + (math.sin(value * math.pi) * 0.6);
                      // Blinking effect: opacity drops and comes back
                      final opacity = 1.0 - (math.sin(value * math.pi * 2) * 0.5).abs();
                      
                      return GestureDetector(
                        onTap: () {
                          if (value < 1.0) {
                            _fairyKey.currentState?.playInstruction();
                          }
                        },
                        child: Transform.scale(
                          scale: scale,
                          child: Opacity(
                            opacity: opacity,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  const BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                                  if (value > 0)
                                    BoxShadow(
                                      color: Colors.amberAccent.withValues(alpha: value), 
                                      blurRadius: 15 * value, 
                                      spreadRadius: 5 * value
                                    ),
                                ],
                              ),
                              child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 28),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            // Dynamic Mission Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: _buildMissionWidget(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      floatingActionButton: _getInstructionAudio() != null 
          ? SizedBox(
              width: 150, 
              height: 200, 
              child: FairyInstruction(
                key: _fairyKey,
                audioPath: _getInstructionAudio()!,
                hideButtonWhenNotPlaying: true,
              )
            ) 
          : null,
    );
  }

  Widget _buildMissionWidget() {
    switch (widget.mission.activityType) {
      case 'listening_game':
        return ListeningMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'finding_game':
        return FindingMissionWidget(
          mission: widget.mission, 
          onProgress: _onProgressUpdated,
          playFairyAudio: (path) => _fairyKey.currentState?.playCustomAudio(path),
        );
      case 'sorting_game':
        return SortingMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'counting_game':
        return CountingMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'drawing_game':
        return DrawingMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated);
      case 'memory_game':
        return MemoryMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'pattern_game':
        return PatternMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'shadow_game':
        return ShadowMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'size_game':
        return SizeMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated, onError: () => _fairyKey.currentState?.playCustomAudio('audio/fairy_try_again.mp3'));
      case 'sharing_game':
        return SharingMissionWidget(mission: widget.mission, onProgress: _onProgressUpdated);
      default:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction_rounded, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                "Coming Soon:\n${widget.mission.activityType}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ],
          ),
        );
    }
  }
}
