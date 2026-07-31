import 'package:flutter/material.dart';

import '../../../../core/localization/localized_text.dart';
import '../../models/explorer_activity.dart';
import '../../widgets/explorer_background.dart';
import '../../widgets/explorer_title_bar.dart';
import '../../widgets/seed_diary/seed_diary_ui_kit.dart';
import 'seed_diary_prediction_screen.dart';

const _plantLabDir = 'assets/images/little_explorer/plant/plant_lab';

class _Step {
  const _Step(this.imageAsset, this.siAudioPath, this.si, this.ta, this.en);
  final String imageAsset;
  final String siAudioPath;
  final String si;
  final String ta;
  final String en;
}

const _steps = [
  _Step('$_plantLabDir/pot.png', 'get_small_bucket.wav', 'කුඩා බඳුනක් ගන්න.',
      'ஒரு சிறிய குடுவையை எடுக்கவும்.', 'Take a small pot.'),
  _Step('$_plantLabDir/add_soil.png', 'add_soil.wav', 'පස් ටිකක් දමන්න.',
      'சிறிது மண்ணை போடுங்கள்.', 'Add some soil.'),
  _Step('$_plantLabDir/add_seeds.jpg', 'add_seeds.wav', 'බීජයක් දමන්න.',
      'ஒரு விதையை போடுங்கள்.', 'Put a seed.'),
  _Step('$_plantLabDir/add_water.jpg', 'add_water.wav', 'වතුර ටිකක් දමන්න.',
      'சிறிது தண்ணீர் ஊற்றுங்கள்.', 'Add a little water.'),
  _Step(
      '$_plantLabDir/keep_plant_sunlight.webp',
      'keep_gets_sunlight.wav',
      'හිරු එළිය ලැබෙන තැනක තබන්න.',
      'சூரிய ஒளி கிடைக்கும் இடத்தில் வையுங்கள்.',
      'Keep it where it gets sunlight.'),
  _Step(
      '$_plantLabDir/keep_observe.jpg',
      'observe_few_days.wav',
      'දින කිහිපයක් හොඳින් බලමු.',
      'சில நாட்கள் கவனமாக பார்ப்போம்.',
      "Let's observe it for a few days."),
];

/// The 6-step "how to plant a seed" walkthrough — one big cute card per step,
/// shown before the child confirms the seed is planted.
class SeedDiaryInstructionScreen extends StatefulWidget {
  const SeedDiaryInstructionScreen({
    required this.activity,
    required this.color,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;

  @override
  State<SeedDiaryInstructionScreen> createState() =>
      _SeedDiaryInstructionScreenState();
}

class _SeedDiaryInstructionScreenState
    extends State<SeedDiaryInstructionScreen> {
  int _index = 0;

  void _playStep(int index) {
    final step = _steps[index];
    SeedDiaryAudio.speak(
      siAudioPath: 'assets/audio/little_explorer/sinhala/${step.siAudioPath}',
      taText: step.ta,
      enText: step.en,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playStep(_index));
  }

  String _label(String si, String ta, String en) {
    switch (AppLanguageScope.code) {
      case 'ta':
        return ta;
      case 'en':
        return en;
      default:
        return si;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final isLast = _index == _steps.length - 1;
    final step = _steps[_index];

    return Scaffold(
      backgroundColor: const Color(0xFFEFF8EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: _label('බීජය සිටුවමු', 'விதை நடுவோம்', "Let's plant it"),
          color: color,
          decoration: '🪴',
        ),
        actions: [
          ExplorerCloseButton(
            color: color,
            onTap: () => closeSeedDiaryFlow(context),
          ),
        ],
      ),
      body: ExplorerBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_steps.length, (i) {
                    final active = i <= _index;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 22 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: active ? color : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                    );
                  }),
                ),
                Expanded(
                  child: Center(
                    child: SeedDiaryCard(
                      key: ValueKey(_index),
                      color: color,
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SeedDiaryImage(
                            assetPath: step.imageAsset,
                            width: 160,
                            height: 160,
                            borderRadius: 24,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  _label(step.si, step.ta, step.en),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF33433C),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SeedDiaryAudioButton(
                                color: color,
                                onTap: () => _playStep(_index),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SeedDiaryPrimaryButton(
                  color: color,
                  label: isLast
                      ? _label('මම බීජය සිටුවා අවසන්',
                          'நான் விதை நட்டுவிட்டேன்', 'I planted the seed')
                      : _label('ඊළඟට', 'அடுத்து', 'Next'),
                  onTap: () {
                    if (isLast) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          settings: kSeedDiaryRouteSettings,
                          builder: (_) => SeedDiaryPredictionScreen(
                            activity: widget.activity,
                            color: color,
                          ),
                        ),
                      );
                    } else {
                      setState(() => _index++);
                      _playStep(_index);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
