import 'package:flutter/material.dart';

import '../../../../core/localization/localized_text.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/seed_diary_api_service.dart';
import '../../data/seed_diary_observation_model.dart';
import '../../models/explorer_activity.dart';
import '../../widgets/explorer_background.dart';
import '../../widgets/explorer_title_bar.dart';
import '../../widgets/seed_diary/seed_diary_option_card.dart';
import '../../widgets/seed_diary/seed_diary_ui_kit.dart';
import 'seed_diary_calendar_screen.dart';

const _seedPlantedImageFallback =
    'assets/images/little_explorer/plant/plant_lab/add_seeds.jpg';

/// Day-1 screen: the child predicts what will happen, then confirming saves
/// the very first calendar record (`selectedOptionKey: 'seed_planted'`) with
/// that prediction attached — this is the first backend save in the flow, so
/// it's also where the activity is marked completed for the first time.
class SeedDiaryPredictionScreen extends StatefulWidget {
  const SeedDiaryPredictionScreen({
    required this.activity,
    required this.color,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;

  @override
  State<SeedDiaryPredictionScreen> createState() =>
      _SeedDiaryPredictionScreenState();
}

class _SeedDiaryPredictionScreenState
    extends State<SeedDiaryPredictionScreen> {
  String? _selectedKey;
  bool _saving = false;
  String? _error;

  final _api = SeedDiaryApiService();

  /// The same 3 image-backed options used by the later daily-observation
  /// screen (`grew_taller` / `more_leaves` / `no_change`) — reused here so the
  /// Day-1 prediction shows the real plant-lab photos instead of guessing
  /// with bare text.
  List<Map<String, dynamic>> get _options =>
      List<Map<String, dynamic>>.from(widget.activity.data['options'] as List);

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

  Future<void> _onConfirm() async {
    final selectedKey = _selectedKey;
    if (selectedKey == null || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final auth = AuthService();
      final childId = await auth.activeChildId();
      if (childId == null) {
        throw const SeedDiaryException(
          'Please choose an active child profile first.',
        );
      }
      final selectedOption =
          _options.firstWhere((o) => o['key'] == selectedKey);
      final predictionLabel = selectedOption['label'] as LocalizedText;
      final now = DateTime.now();
      final imageAsset =
          widget.activity.data['seedPlantedImageAsset'] as String? ??
              _seedPlantedImageFallback;

      final observation = SeedDiaryObservation(
        childId: childId,
        activityId: widget.activity.id,
        observationDate: DateTime(now.year, now.month, now.day),
        selectedOptionKey: SeedDiaryOptionKeys.seedPlanted,
        selectedLabelSi: 'බීජය සිටුවා ඇත',
        selectedLabelTa: 'விதை நட்டுவிட்டோம்',
        selectedLabelEn: 'Seed Planted',
        selectedImageAsset: imageAsset,
        predictionKey: selectedOption['key'] as String,
        predictionLabelSi: predictionLabel.si,
        predictionLabelTa: predictionLabel.ta ?? predictionLabel.si,
        predictionLabelEn: predictionLabel.en ?? predictionLabel.si,
      );

      await _api.saveObservation(observation);
      if (!mounted) return;
      await markSeedDiaryCompletedIfNeeded(widget.activity, context);
      if (!mounted) return;
      await _showSuccess();
    } on SeedDiaryException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSuccess() async {
    final activity = widget.activity;
    final color = widget.color;
    await showSeedDiarySuccessDialog(
      context,
      message: _label(
        'නියමයි! බීජය සිටුවා අවසන්.',
        'அருமை! விதை நட்டு முடிந்தது.',
        "Great! The seed is planted.",
      ),
      actions: [
        SeedDiaryPrimaryButton(
          color: color,
          label: _label('කැලැන්ඩරය බලන්න', 'நாட்காட்டியை பார்க்கவும்',
              'View Calendar'),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => SeedDiaryCalendarScreen(
                  activity: activity,
                  color: color,
                ),
              ),
              (route) => route.isFirst,
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: _label('අනුමානය', 'ஊகம்', 'Prediction'),
          color: color,
          decoration: '🔮',
        ),
      ),
      body: ExplorerBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  _label(
                    'බීජයට වතුර දුන්නොත් මොකද වෙන්නේ?',
                    'விதைக்கு தண்ணீர் ஊற்றினால் என்ன ஆகும்?',
                    'What will happen if we give water to the seed?',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF33433C),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: _options.map((option) {
                    final key = option['key'] as String;
                    final label = (option['label'] as LocalizedText).of(context);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SeedDiaryOptionCard(
                          label: label,
                          imageAsset: option['imageAsset'] as String?,
                          selected: _selectedKey == key,
                          color: color,
                          onTap: () => setState(() => _selectedKey = key),
                          onReplayAudio: () => SeedDiaryAudio.speak(
                            siAudioPath: option['siAudioPath'] as String?,
                            taText: (option['label'] as LocalizedText).ta,
                            enText: (option['label'] as LocalizedText).en,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                  ),
                ],
                const Spacer(),
                SeedDiaryPrimaryButton(
                  color: color,
                  label: _label(
                    'මම බීජය සිටුවා අවසන්',
                    'நான் விதை நட்டுவிட்டேன்',
                    'I planted the seed',
                  ),
                  enabled: _selectedKey != null,
                  loading: _saving,
                  onTap: _onConfirm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
