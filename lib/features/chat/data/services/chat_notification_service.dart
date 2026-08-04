import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/foundation.dart';
import 'package:early_learning_flutter_app/core/assets/app_assets.dart';

/// Handles in-app notification sounds and vibrations for new chat messages.
/// Reads user preferences (chat_sound_notifications, chat_vibe_notifications)
/// and plays sound / vibrates accordingly.
class ChatNotificationService {
  static final ChatNotificationService _instance = ChatNotificationService._internal();
  factory ChatNotificationService() => _instance;
  ChatNotificationService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Call this when a new message arrives from another user.
  /// [insideRoom] — true if the user is currently viewing this chat room.
  /// When inside the room we skip the sound to avoid annoyance but still vibrate.
  Future<void> notifyNewMessage({bool insideRoom = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final soundEnabled = prefs.getBool('chat_sound_notifications') ?? true;
      final vibeEnabled  = prefs.getBool('chat_vibe_notifications')  ?? true;

      // ── Sound ──────────────────────────────────────────────────────────────
      if (soundEnabled && !insideRoom) {
        try {
          await _audioPlayer.stop();
          await _audioPlayer.play(
            AppAssets.audioSource('audio/chat/notification.wav'),
          );
        } catch (e) {
          debugPrint('ChatNotificationService: sound error – $e');
        }
      }

      // ── Vibration ──────────────────────────────────────────────────────────
      if (vibeEnabled) {
        try {
          final bool hasVibrator = (await Vibration.hasVibrator()) == true;
          if (hasVibrator) {
            if (insideRoom) {
              // Subtle single pulse when already in chat
              Vibration.vibrate(duration: 50);
            } else {
              // Double pulse pattern for new message notification
              Vibration.vibrate(pattern: [0, 80, 120, 80]);
            }
          }
        } catch (e) {
          debugPrint('ChatNotificationService: vibration error – $e');
        }
      }
    } catch (e) {
      debugPrint('ChatNotificationService: error – $e');
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
