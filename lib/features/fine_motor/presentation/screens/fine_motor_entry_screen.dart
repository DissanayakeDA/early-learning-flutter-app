import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import 'age_level_screen.dart';

/// Entry point for the merged BrightSteps **fine-motor** module.
///
/// The module keeps its own offline-first [ProgressRepository] singleton (stars,
/// portfolio, per-skill levels). When launched from inside the host app we make
/// sure that store and the audio engine are loaded and aligned to the app's
/// current language before showing the module's own age-level flow.
class FineMotorEntryScreen extends StatefulWidget {
  const FineMotorEntryScreen({super.key, this.languageCode});

  /// The host app's active locale code (e.g. `si`, `ta`). `ta` maps to Tamil;
  /// anything else falls back to the module's Sinhala-first default.
  final String? languageCode;

  @override
  State<FineMotorEntryScreen> createState() => _FineMotorEntryScreenState();
}

class _FineMotorEntryScreenState extends State<FineMotorEntryScreen> {
  late final Future<void> _boot = _bootstrap();

  Future<void> _bootstrap() async {
    await ProgressRepository.instance.load();
    await AudioService.instance.init();
    final language =
        widget.languageCode == 'ta' ? AppLanguage.tamil : AppLanguage.sinhala;
    if (ProgressRepository.instance.selectedLanguage != language) {
      await ProgressRepository.instance.setLanguage(language);
    }
    await AudioService.instance.setAppLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _boot,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return const AgeLevelScreen();
      },
    );
  }
}
