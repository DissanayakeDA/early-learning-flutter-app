import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizer.dart';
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

  void _onComplete(double accuracy) {
    final stars = accuracy >= 0.97
        ? 3
        : accuracy >= 0.9
            ? 2
            : 1;
    AudioService.instance.say(Str.wellDone);
    finishActivity(stars: stars, accuracy: accuracy);
  }

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      onHint: () => AudioService.instance.say(Str.trySlowly),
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
