import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../../features/letter_practice/presentation/screens/letter_practice_screen.dart';

/// Entry point for launching the fine-motor **අකුරු ලියමු** (letter practice)
/// directly from the main home screen. Bootstraps the fine-motor stores and
/// audio engine, then shows [LetterPracticeScreen].
class LetterPracticeEntryScreen extends StatefulWidget {
  const LetterPracticeEntryScreen({super.key, this.languageCode});

  final String? languageCode;

  @override
  State<LetterPracticeEntryScreen> createState() =>
      _LetterPracticeEntryScreenState();
}

class _LetterPracticeEntryScreenState extends State<LetterPracticeEntryScreen> {
  late final Future<void> _boot = _bootstrap();

  Future<void> _bootstrap() async {
    await ProgressRepository.instance.load();
    await AudioService.instance.init();
    final language = switch (widget.languageCode) {
      'ta' => AppLanguage.tamil,
      'en' => AppLanguage.english,
      _ => AppLanguage.sinhala,
    };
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
        return const LetterPracticeScreen();
      },
    );
  }
}
