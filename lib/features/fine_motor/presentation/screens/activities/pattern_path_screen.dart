import 'package:flutter/material.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/constants/app_strings_si.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/models.dart';
import '../../widgets/activity_scaffold.dart';
import '../activity_launcher.dart';

/// Pattern Path (spec 4.6). The child completes a repeating colour pattern
/// (AB, ABC, AABB) by dragging beads into the empty slots — rhythm & spacing
/// practice that underpins later handwriting.
class PatternPathScreen extends StatefulWidget {
  final Activity activity;
  final Activity? next;
  const PatternPathScreen({super.key, required this.activity, this.next});

  @override
  State<PatternPathScreen> createState() => _PatternPathScreenState();
}

class _PatternPathScreenState extends State<PatternPathScreen> with ActivityCompletion {
  @override
  Activity get activity => widget.activity;
  @override
  Activity? get next => widget.next;

  // The full target sequence of colour indices, e.g. AB -> [0,1,0,1,0,1].
  late final List<int> _target;
  // Slots: filled colour index, or null if empty & awaiting the child.
  late final List<int?> _slots;
  late final List<Color> _palette;

  @override
  void initState() {
    super.initState();
    final pattern = (widget.activity.config['pattern'] as String?) ?? 'AB';
    _palette = AppColors.playful.take((widget.activity.config['colors'] as int?) ?? 2).toList();

    final unit = switch (pattern) {
      'ABC' => [0, 1, 2],
      'AABB' => [0, 0, 1, 1],
      'ABAB' => [0, 1, 0, 1],
      'ABBA' => [0, 1, 1, 0],
      'AAB' => [0, 0, 1],
      _ => [0, 1],
    };
    _target = [for (var r = 0; r < 3; r++) ...unit];
    // Show the first unit as a worked example, leave the rest empty.
    _slots = List<int?>.generate(
      _target.length,
      (i) => i < unit.length ? _target[i] : null,
    );
  }

  bool get _complete => !_slots.contains(null);

  void _drop(int slot, int colorIndex) {
    if (_target[slot] == colorIndex) {
      setState(() => _slots[slot] = colorIndex);
      AudioService.instance.say('හරි!');
      if (_complete) {
        Future.delayed(const Duration(milliseconds: 300),
            () => finishActivity(stars: 3, accuracy: 1.0));
      }
    } else {
      AudioService.instance.say(Str.trySlowly); // gentle, no penalty
    }
  }

  Widget _bead(Color c, {double size = 50}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [Colors.white.withOpacity(0.7), c],
            center: const Alignment(-0.4, -0.4),
            radius: 0.9,
          ),
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ActivityScaffold(
      activity: widget.activity,
      backgroundAsset: Assets.meadow2,
      onHint: () => AudioService.instance.say(Str.promptRepeatPattern),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // The pattern string with empty slots as drag targets.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _slots.length; i++)
                  _slots[i] != null
                      ? _bead(_palette[_slots[i]!])
                      : DragTarget<int>(
                          onAcceptWithDetails: (d) => _drop(i, d.data),
                          builder: (_, cand, __) => Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: cand.isNotEmpty
                                  ? AppColors.sun.withOpacity(0.4)
                                  : Colors.black12,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.inkSoft,
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: const Icon(Icons.add, color: AppColors.inkSoft),
                          ),
                        ),
              ],
            ),
          ),
          const Icon(Icons.south_rounded, color: Colors.white, size: 36),
          // The bead tray to drag from.
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.grape.withOpacity(0.85),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Wrap(
              spacing: 16,
              children: [
                for (var i = 0; i < _palette.length; i++)
                  Draggable<int>(
                    data: i,
                    feedback: _bead(_palette[i], size: 60),
                    childWhenDragging: Opacity(opacity: 0.4, child: _bead(_palette[i])),
                    child: _bead(_palette[i]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
