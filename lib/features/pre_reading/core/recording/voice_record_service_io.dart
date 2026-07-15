import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

// class VoiceRecordService {
//   VoiceRecordService._();
//   static final VoiceRecordService instance = VoiceRecordService._();

//   final AudioRecorder _recorder = AudioRecorder();
//   String? lastRecordingPath;

//   Future<bool> get hasPermission async {
//     try {
//       return await _recorder.hasPermission();
//     } catch (_) {
//       return false;
//     }
//   }

//   Future<String?> start(String activityId) async {
//     try {
//       if (!await _recorder.hasPermission()) return null;
//       final dir = await getApplicationDocumentsDirectory();
//       final voiceDir = Directory('${dir.path}/voice_portfolio');
//       if (!voiceDir.existsSync()) voiceDir.createSync(recursive: true);
//       final path = '${voiceDir.path}/${activityId}_${DateTime.now().millisecondsSinceEpoch}.m4a';
//       await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
//       lastRecordingPath = path;
//       return path;
//     } catch (error) {
//       debugPrint('Voice start error: $error');
//       return null;
//     }
//   }

//   Future<String?> stop() async {
//     try {
//       final path = await _recorder.stop();
//       lastRecordingPath = path ?? lastRecordingPath;
//       return lastRecordingPath;
//     } catch (error) {
//       debugPrint('Voice stop error: $error');
//       return null;
//     }
//   }

//   Future<bool> isRecording() => _recorder.isRecording();

//   Future<void> dispose() async => _recorder.dispose();
// }








class VoiceRecordService {
  VoiceRecordService._();
  static final VoiceRecordService instance = VoiceRecordService._();

  final AudioRecorder _recorder = AudioRecorder();
  String? lastRecordingPath;

  Future<bool> get hasPermission async {
    try {
      return await _recorder.hasPermission();
    } catch (_) {
      return false;
    }
  }

  Future<String?> start(String activityId) async {
    try {
      if (!await _recorder.hasPermission()) return null;
      final dir = await getApplicationDocumentsDirectory();
      final voiceDir = Directory('${dir.path}/voice_portfolio');
      if (!voiceDir.existsSync()) voiceDir.createSync(recursive: true);
      final path = '${voiceDir.path}/${activityId}_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      lastRecordingPath = path;
      return path;
    } catch (error) {
      debugPrint('Voice start error: $error');
      return null;
    }
  }

  Future<String?> stop() async {
    try {
      final path = await _recorder.stop();
      lastRecordingPath = path ?? lastRecordingPath;
      return lastRecordingPath;
    } catch (error) {
      debugPrint('Voice stop error: $error');
      return null;
    }
  }

  Future<bool> isRecording() => _recorder.isRecording();

  Future<void> dispose() async => _recorder.dispose();
}
