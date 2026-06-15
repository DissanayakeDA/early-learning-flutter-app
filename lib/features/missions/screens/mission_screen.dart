import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/models/mission_model.dart';
import '../widgets/listening_mission_widget.dart';
import '../widgets/finding_mission_widget.dart';
import '../widgets/sorting_mission_widget.dart';
import '../widgets/counting_mission_widget.dart';
import '../widgets/drawing_mission_widget.dart';
import '../widgets/gamification_overlay.dart';
import '../../themes/presentation/widgets/fairy_instruction.dart';

class MissionScreen extends StatefulWidget {
  final MissionModel mission;
  
  const MissionScreen({Key? key, required this.mission}) : super(key: key);

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  double _progress = 0.0;
  bool _isComplete = false;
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
        return 'audio/fairy_draw_home.mp3'; // Fallback
      default:
        return 'audio/fairy_welcome_map.mp3'; // fallback
    }
  }

  void _onProgressUpdated(double progress) {
    if (_isComplete) return;
    
    setState(() {
      _progress = progress;
    });
    // Removed auto-complete logic so individual missions can show their own popups
  }

  void _onMissionComplete() {
    setState(() {
      _isComplete = true;
    });
    
    // Show the success overlay with a small delay for dramatic effect
    Future.delayed(const Duration(milliseconds: 500), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder: (_) => const GamificationOverlay(),
      ).then((_) {
        // Return to map after overlay is dismissed
        Navigator.of(context).pop();
      });
    });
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
                                  BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3)),
                                  if (value > 0)
                                    BoxShadow(
                                      color: Colors.amberAccent.withOpacity(value), 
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
