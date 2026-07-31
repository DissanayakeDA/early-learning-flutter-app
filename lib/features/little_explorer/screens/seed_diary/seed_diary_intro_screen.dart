import 'package:flutter/material.dart';

import '../../../../core/localization/localized_text.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/little_explorer_data.dart';
import '../../data/seed_diary_api_service.dart';
import '../../models/explorer_activity.dart';
import '../../widgets/explorer_background.dart';
import '../../widgets/explorer_stars_badge.dart';
import '../../widgets/explorer_title_bar.dart';
import '../../widgets/seed_diary/seed_diary_ui_kit.dart';
import 'seed_diary_calendar_screen.dart';
import 'seed_diary_instruction_screen.dart';

/// Entry point for the "My Seed Diary" activity — pushed instead of the
/// generic `ExplorerActivityPlayerScreen` (see `explorer_zone_detail_screen`)
/// whenever `activity.id == 'seed_diary'`.
///
/// On load it checks whether the active child already has saved
/// observations: if so, it skips straight to the calendar (so returning on
/// day 2+ doesn't repeat onboarding); otherwise it shows the intro card that
/// starts the plant-a-seed flow.
class SeedDiaryIntroScreen extends StatefulWidget {
  const SeedDiaryIntroScreen({
    required this.activity,
    required this.color,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;

  @override
  State<SeedDiaryIntroScreen> createState() => _SeedDiaryIntroScreenState();
}

class _SeedDiaryIntroScreenState extends State<SeedDiaryIntroScreen> {
  bool _checking = true;
  final _api = SeedDiaryApiService();

  @override
  void initState() {
    super.initState();
    _checkExistingHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playIntro());
  }

  Future<void> _playIntro() async {
    final activity = widget.activity;
    await SeedDiaryAudio.speakSequence(
      // This must be the first guide: it tells the child to do the planting
      // activity together with a parent/guardian.
      siAudioPaths: const [
        'assets/audio/little_explorer/sinhala/seed_diary_instruction_parent.wav',
        'assets/audio/little_explorer/sinhala/plant_the_seed.wav',
      ],
      taTexts: [activity.title.ta, activity.description.ta, activity.prompt.ta]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .toList(),
      enTexts: [activity.title.en, activity.description.en, activity.prompt.en]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }

  Future<void> _checkExistingHistory() async {
    try {
      final auth = AuthService();
      final childId = await auth.activeChildId();
      if (childId == null) {
        if (mounted) setState(() => _checking = false);
        return;
      }
      final observations =
          await _api.getObservations(childId, widget.activity.id);
      if (!mounted) return;
      if (observations.isNotEmpty) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            settings: kSeedDiaryRouteSettings,
            builder: (_) => SeedDiaryCalendarScreen(
              activity: widget.activity,
              color: widget.color,
            ),
          ),
        );
        return;
      }
      setState(() => _checking = false);
    } catch (_) {
      // A failed history check must not block onboarding — treat it the same
      // as "no observations yet" so the child can still plant their seed.
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final color = widget.color;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: activity.title.of(context),
          color: color,
          decoration: '🌱',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: ExplorerStarsBadge(stars: totalExplorerStars)),
          ),
        ],
      ),
      body: ExplorerBackground(
        child: SafeArea(
          child: _checking
              ? const Center(child: CircularProgressIndicator())
              : _IntroContent(activity: activity, color: color),
        ),
      ),
    );
  }
}

class _IntroContent extends StatelessWidget {
  const _IntroContent({required this.activity, required this.color});

  final ExplorerActivity activity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SeedDiaryImage(
            assetPath: activity.iconAsset ??
                'assets/images/little_explorer/plant/seed.jpg',
            width: 280,
            height: 280,
            borderRadius: 48,
          ),
          const SizedBox(height: 32),
          SeedDiaryPrimaryButton(
            color: color,
            label: _letsPlantLabel(context),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  settings: kSeedDiaryRouteSettings,
                  builder: (_) => SeedDiaryInstructionScreen(
                    activity: activity,
                    color: color,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _letsPlantLabel(BuildContext context) {
    switch (AppLanguageScope.code) {
      case 'ta':
        return 'விதை நடுவோம்';
      case 'en':
        return "Let's Plant a Seed";
      default:
        return 'බීජය සිටුවමු';
    }
  }
}
