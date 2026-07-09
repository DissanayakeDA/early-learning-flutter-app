import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/models/mission_model.dart';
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
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9), // Light, friendly green background
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 56), // Spacing for the floating back button
                // Dynamic Mission Area
                Expanded(
                  child: ClipRRect(
                    child: _buildMissionWidget(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
            // Cute Floating Back Button
            Positioned(
              top: 16,
              left: 16,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.close_rounded, color: Colors.grey, size: 28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // Fairy removed per user request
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
