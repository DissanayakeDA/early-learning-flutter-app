import 'package:flutter/material.dart';

import '../../data/repositories/evidence_service.dart';
import '../../domain/entities/enums.dart';
import 'level_select_screen.dart';

/// Entry point for the merged BrightSteps **pre-reading** module.
///
/// The module keeps its own offline-first [EvidenceService] singleton (stars,
/// child name, level). When launched from inside the host app we make sure that
/// store is loaded and aligned to the app's current language before showing the
/// module's own level-select flow.
class PreReadingEntryScreen extends StatefulWidget {
  const PreReadingEntryScreen({super.key, this.languageCode});

  /// The host app's active locale code (e.g. `si`, `ta`). `ta` maps to Tamil;
  /// anything else falls back to the module's Sinhala-first default.
  final String? languageCode;

  @override
  State<PreReadingEntryScreen> createState() => _PreReadingEntryScreenState();
}

class _PreReadingEntryScreenState extends State<PreReadingEntryScreen> {
  late final Future<void> _boot = _bootstrap();

  Future<void> _bootstrap() async {
    await EvidenceService.instance.load();
    final language = switch (widget.languageCode) {
      'ta' => AppLanguage.tamil,
      'en' => AppLanguage.english,
      _ => AppLanguage.sinhala,
    };
    if (EvidenceService.instance.selectedLanguage != language) {
      await EvidenceService.instance.setLanguage(language);
    }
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
        return const LevelSelectScreen();
      },
    );
  }
}
