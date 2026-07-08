import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizer.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../../widgets/trace_engine.dart';
import '../activity_launcher.dart';

/// Line Land / Shape Garden / Cutting Readiness.
/// The child traces a guide path; accuracy maps to 1-3 stars (never below 1).
class TraceActivityScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  const TraceActivityScreen({super.key, required this.activity, this.next});

  @override
  State<TraceActivityScreen> createState() => _TraceActivityScreenState();
}

class _TraceActivityScreenState extends State<TraceActivityScreen>
    with ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  late final List<Offset> _guide;
  late final bool _cutting;
  late final double _tolerance;

  bool _hintDemoReady = false;

  bool get _shouldShowHintDemo =>
      widget.activity.kind == ActivityKind.lineTrace ||
      widget.activity.kind == ActivityKind.shapeTrace;

  @override
  void initState() {
    super.initState();
    final cfg = widget.activity.config;
    _cutting = cfg['cutting'] == true;
    _tolerance = (cfg['tolerance'] as num?)?.toDouble() ?? 44.0;
    if (cfg.containsKey('shape')) {
      _guide = GuidePaths.forShape(cfg['shape'] as String);
    } else {
      _guide = GuidePaths.forStroke(cfg['stroke'] as String? ?? 'vertical');
    }
  }

  void _startHintDemoAfterIntro() {
    if (!_shouldShowHintDemo || _hintDemoReady || !mounted) return;

    setState(() {
      _hintDemoReady = true;
    });
  }

  void _onComplete(double accuracy) {
    final stars = accuracy >= 0.97
        ? 3
        : accuracy >= 0.9
            ? 2
            : 1;
    AudioService.instance.say(Str.wellDone);
    finishActivity(stars: stars, accuracy: accuracy);
  }

  String get _activityHint {
    final cfg = widget.activity.config;
    final key = (cfg['shape'] ?? cfg['stroke'] ?? 'line').toString();

    return switch (AppLocalizer.currentLanguage) {
      AppLanguage.tamil => _tamilHint(key),
      AppLanguage.english => _englishHint(key),
      AppLanguage.sinhala => _sinhalaHint(key),
    };
  }

  String _sinhalaHint(String key) {
    return switch (key) {
      'vertical' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. වැහි බිංදුවක් පහළට වැටෙනවා වගේ රේඛාව දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න. මැදදී නවත්තුවොත් එතැනින්ම ආයෙත් පටන් ගන්න පුළුවන්.',
      'horizontal' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. මාවත දිගේ වමෙන් දකුණට හෙමින් ඇඟිල්ල ගෙනියන්න. මැදදී නවත්තුවොත් ඉතිරි කොටස එතැනින්ම කරන්න.',
      'diagonal' || 'slant' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. කඳු මාවතක් නැගිනවා වගේ ඇල රේඛාව දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'curve' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. ගඟක් වගේ වක්‍ර මාවත දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න. නවත්තපු තැනින්ම නැවත ඉදිරියට කරගෙන යන්න පුළුවන්.',
      'zigzag' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. කඳු මාවතේ වංගුවෙන් වංගුවට හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'wave' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. සර්පයාගේ මග වගේ රැළි මාවත දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'circle' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. රවුම වටේ හෙමින් ඇඟිල්ල ගෙනිහින් අවසානයට එන්න.',
      'oval' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. බිත්තර හැඩය වටේ හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'square' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. හතර පැත්ත දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න. කොන්වලදී ටිකක් නවතිලා හැරෙන්න.',
      'triangle' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. වහලයක් වගේ පැති තුන දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'rectangle' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. දිග හතරැස් හැඩයේ පැති දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න.',
      'star' =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. තාරකාවේ තුඩෙන් තුඩට හෙමින් ඇඟිල්ල ගෙනියන්න.',
      _ =>
        'චූටි පැටියෝ, කොළ පාට තැනින් පටන් ගන්න. මාවත දිගේ හෙමින් ඇඟිල්ල ගෙනියන්න. නවත්තපු තැනින්ම ආයෙත් පටන් ගන්න පුළුවන්.',
    };
  }

  String _tamilHint(String key) {
    return switch (key) {
      'vertical' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. மழைத்துளி கீழே விழுவது போல கோட்டின் வழியாக மெதுவாக விரலை நகர்த்து. நடுவில் நிறுத்தினால் அதே இடத்திலிருந்து தொடரலாம்.',
      'horizontal' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. பாதையின் வழியாக இடமிருந்து வலமாக மெதுவாக விரலை நகர்த்து. நடுவில் நிறுத்தினால் மீதியை அதே இடத்திலிருந்து தொடரலாம்.',
      'diagonal' || 'slant' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. மலைப் பாதையில் ஏறுவது போல சாய்ந்த கோட்டின் வழியாக மெதுவாக விரலை நகர்த்து.',
      'curve' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. ஆற்றைப் போல வளைந்த பாதையின் வழியாக மெதுவாக விரலை நகர்த்து. நிறுத்திய இடத்திலிருந்து மீண்டும் தொடரலாம்.',
      'zigzag' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. மலைப் பாதையின் ஒவ்வொரு வளைவாக மெதுவாக விரலை நகர்த்து.',
      'wave' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. பாம்பின் பாதையைப் போல அலை பாதையின் வழியாக மெதுவாக விரலை நகர்த்து.',
      'circle' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. வட்டத்தைச் சுற்றி மெதுவாக விரலை நகர்த்தி முடிவிற்கு வா.',
      'oval' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. முட்டை வடிவத்தைச் சுற்றி மெதுவாக விரலை நகர்த்து.',
      'square' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. நான்கு பக்கங்களின் வழியாக மெதுவாக விரலை நகர்த்து. மூலைகளில் மெதுவாக திரும்பு.',
      'triangle' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. கூரையைப் போல மூன்று பக்கங்களின் வழியாக மெதுவாக விரலை நகர்த்து.',
      'rectangle' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. நீளமான செவ்வகத்தின் பக்கங்களின் வழியாக மெதுவாக விரலை நகர்த்து.',
      'star' =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. நட்சத்திரத்தின் முனையிலிருந்து முனைக்கு மெதுவாக விரலை நகர்த்து.',
      _ =>
        'குட்டி செல்லமே, பச்சை இடத்தில் தொடங்கு. பாதையின் வழியாக மெதுவாக விரலை நகர்த்து. நிறுத்திய இடத்திலிருந்து மீண்டும் தொடரலாம்.',
    };
  }

  String _englishHint(String key) {
    return switch (key) {
      'vertical' =>
        'Little one, start from the green point. Move your finger slowly down the line like a raindrop. If you stop in the middle, continue from the same place.',
      'horizontal' =>
        'Little one, start from the green point. Move your finger slowly from left to right along the path. If you stop in the middle, continue from the same place.',
      'diagonal' || 'slant' =>
        'Little one, start from the green point. Move your finger slowly along the slanting mountain path.',
      'curve' =>
        'Little one, start from the green point. Follow the curved river path slowly. If you stop, continue from the same place.',
      'zigzag' =>
        'Little one, start from the green point. Follow each turn of the mountain path slowly.',
      'wave' =>
        'Little one, start from the green point. Follow the wavy snake path slowly.',
      'circle' =>
        'Little one, start from the green point. Go slowly around the circle and come to the end.',
      'oval' =>
        'Little one, start from the green point. Go slowly around the egg shape.',
      'square' =>
        'Little one, start from the green point. Move slowly along the four sides. Turn carefully at each corner.',
      'triangle' =>
        'Little one, start from the green point. Follow the three sides like a roof.',
      'rectangle' =>
        'Little one, start from the green point. Move slowly along the long rectangle sides.',
      'star' =>
        'Little one, start from the green point. Move slowly from point to point around the star.',
      _ =>
        'Little one, start from the green point. Move your finger slowly along the path. If you stop, continue from the same place.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      onHint: () => AudioService.instance.say(_activityHint),
      onIntroComplete: _startHintDemoAfterIntro,
      body: Column(
        children: [
          if (_cutting)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.berry.withOpacity(0.92),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                Str.adultSupervision.l10n,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.65),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 4),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: TracePad(
                  unitGuide: _guide,
                  tolerance: _tolerance,
                  cutting: _cutting,
                  trailColor: _cutting ? AppColors.mintDeep : AppColors.berry,
                  enableHintDemo: _shouldShowHintDemo && _hintDemoReady,
                  onComplete: _onComplete,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

