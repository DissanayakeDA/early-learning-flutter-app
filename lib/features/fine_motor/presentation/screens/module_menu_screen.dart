// import 'package:flutter/material.dart';
// import '../../core/audio/audio_service.dart';
// import '../../core/constants/asset_paths.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/localization/app_localizer.dart';
// import '../../domain/entities/enums.dart';
// import '../../domain/entities/models.dart';
// import 'activity_launcher.dart';
// import '../widgets/app_background.dart';
// import '../widgets/blinking_button.dart';

// /// A single module's activity menu. Each micro-activity is a big, tappable
// /// picture card (image-driven, non-reader friendly). Difficulty rises down the
// /// list, so the activities double as a gentle progression path. Tapping a card
// /// launches the engine and passes the *following* activity as "next", so the
// /// celebration overlay can offer "one more".
// class ModuleMenuScreen extends StatelessWidget {
//   final StudioModule module;
//   const ModuleMenuScreen({super.key, required this.module});

//   @override
//   Widget build(BuildContext context) {
//     final activities = module.activities;
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       body: AppBackground(
//         child: Stack(
//           children: [
//             SafeArea(
//               child: Column(
//                 children: [
//                   _Header(module: module),
//                   Expanded(
//                     child: GridView.builder(
//                       padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
//                       gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//                         maxCrossAxisExtent: 200,
//                         childAspectRatio: 0.86,
//                         crossAxisSpacing: 14,
//                         mainAxisSpacing: 14,
//                       ),
//                       itemCount: activities.length,
//                       itemBuilder: (context, i) => _ActivityCard(
//                         activity: activities[i],
//                         index: i,
//                         onTap: () {
//                           AudioService.instance.say(activities[i].titleSi.l10n);
//                           final next = i + 1 < activities.length ? activities[i + 1] : null;
//                           openActivity(context, activities[i], next: next);
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Positioned(
//               top: MediaQuery.of(context).padding.top + 6,
//               left: 10,
//               child: _CircleBtn(
//                 icon: Icons.arrow_back_rounded,
//                 color: AppColors.berry,
//                 onTap: () => Navigator.of(context).maybePop(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _Header extends StatelessWidget {
//   final StudioModule module;
//   const _Header({required this.module});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(70, 10, 16, 4),
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               height: 54,
//               alignment: Alignment.center,
//               padding: const EdgeInsets.symmetric(horizontal: 14),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [module.tint, module.tint.withOpacity(0.7)],
//                 ),
//                 borderRadius: BorderRadius.circular(28),
//                 border: Border.all(color: Colors.white, width: 3),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(module.icon, color: Colors.white, size: 26),
//                   const SizedBox(width: 8),
//                   Flexible(
//                     child: Text(
//                       module.titleSi.l10n,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ActivityCard extends StatelessWidget {
//   final Activity activity;
//   final int index;
//   final VoidCallback onTap;
//   const _ActivityCard({required this.activity, required this.index, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final accent = AppColors.playful[index % AppColors.playful.length];
//     // A friendly mascot rotates per card so each tile feels distinct.
//     final mascot = Assets.mascots[index % Assets.mascots.length];
//     return BlinkingButton(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: accent, width: 4),
//             boxShadow: const [
//               BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4)),
//             ],
//           ),
//           clipBehavior: Clip.antiAlias,
//           child: Column(
//             children: [
//               Expanded(
//                 child: Container(
//                   width: double.infinity,
//                   color: accent.withOpacity(0.16),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10),
//                     child: Image.asset(mascot, fit: BoxFit.contain),
//                   ),
//                 ),
//               ),
//               Container(
//                 width: double.infinity,
//                 color: accent,
//                 padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
//                 child: Column(
//                   children: [
//                     Text(
//                       activity.titleSi.l10n,
//                       textAlign: TextAlign.center,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     // Difficulty shown as dots (visual, not numbers/text).
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: List.generate(
//                         5,
//                         (d) => Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 1.5),
//                           width: 7,
//                           height: 7,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: d < activity.difficulty
//                                 ? Colors.white
//                                 : Colors.white.withOpacity(0.35),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _CircleBtn extends StatelessWidget {
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   const _CircleBtn({required this.icon, required this.color, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return BlinkingButton(
//       child: Material(
//         color: color,
//         shape: const CircleBorder(),
//         elevation: 4,
//         child: InkWell(
//           customBorder: const CircleBorder(),
//           onTap: onTap,
//           child: SizedBox(
//             width: 52,
//             height: 52,
//             child: Icon(icon, color: Colors.white, size: 28),
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../../../core/assets/app_assets.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/models.dart';
import '../widgets/app_background.dart';
import '../widgets/blinking_button.dart';
import 'activity_launcher.dart';

class ModuleMenuScreen extends StatelessWidget {
  final StudioModule module;

  const ModuleMenuScreen({
    super.key,
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    final activities = module.activities;

    // මේ screen එකට විතරයි Candy Crush map එක දාන්නේ.
    // Screenshot එකේ තියෙන්නේ ඇඟිලි ව්‍යායාම screen එක නිසා module.id == 'finger_gym'
    final bool showCandyMapOnlyThisScreen = module.id == 'finger_gym';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _Header(module: module),
                  Expanded(
                    child: showCandyMapOnlyThisScreen
                        ? _CandyMap(
                            module: module,
                            activities: activities,
                          )
                        : _ActivityGrid(
                            activities: activities,
                          ),
                  ),
                ],
              ),
            ),

            Positioned(
              top: MediaQuery.of(context).padding.top + 6,
              left: 10,
              child: _CircleBtn(
                icon: Icons.arrow_back_rounded,
                color: AppColors.berry,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final StudioModule module;

  const _Header({
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(70, 10, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 54,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    module.tint,
                    module.tint.withOpacity(0.70),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: module.tint.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    module.icon,
                    color: Colors.white,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      module.titleSi.l10n,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Original card grid - අනිත් module screens වලට මේකම පෙන්වයි.
// -----------------------------------------------------------------------------

class _ActivityGrid extends StatelessWidget {
  final List<Activity> activities;

  const _ActivityGrid({
    required this.activities,
  });

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Center(
        child: Text(
          AppLocalizer.noActivitiesForLevel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.86,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: activities.length,
      itemBuilder: (context, i) => _ActivityCard(
        activity: activities[i],
        index: i,
        onTap: () {
          AudioService.instance.say(activities[i].titleSi.l10n);

          final next = i + 1 < activities.length ? activities[i + 1] : null;

          openActivity(
            context,
            activities[i],
            next: next,
          );
        },
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final int index;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.activity,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.playful[index % AppColors.playful.length];
    final mascot = Assets.mascots[index % Assets.mascots.length];
    final safeDifficulty = activity.difficulty.clamp(1, 5).toInt();

    return BlinkingButton(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: accent,
              width: 4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: accent.withOpacity(0.16),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image(
                      image: AppAssets.image(mascot),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                color: accent,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 6,
                ),
                child: Column(
                  children: [
                    Text(
                      activity.titleSi.l10n,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (d) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: d < safeDifficulty
                                ? Colors.white
                                : Colors.white.withOpacity(0.35),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Candy Crush style map - finger_gym screen එකට විතරයි.
// -----------------------------------------------------------------------------

class _CandyMap extends StatelessWidget {
  final StudioModule module;
  final List<Activity> activities;

  const _CandyMap({
    required this.module,
    required this.activities,
  });

  static const double _nodeSize = 88;
  static const double _verticalGap = 118;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Center(
        child: Text(
          AppLocalizer.noActivitiesForLevel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: ProgressRepository.instance,
      builder: (context, _) {
        final completedIds = ProgressRepository.instance.portfolio
            .map((item) => item.activityId)
            .toSet();

        final firstIncompleteIndex = activities.indexWhere(
          (activity) => !completedIds.contains(activity.id),
        );

        final activeIndex = firstIncompleteIndex == -1
            ? activities.length - 1
            : firstIncompleteIndex;

        return LayoutBuilder(
          builder: (context, constraints) {
            final pathHeight = 190 +
                math.max(0, activities.length - 1) * _verticalGap.toDouble();

            final mapHeight = math.max(
              constraints.maxHeight,
              pathHeight,
            );

            final centers = _buildCenters(
              count: activities.length,
              width: constraints.maxWidth,
              nodeSize: _nodeSize,
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 26),
              child: SizedBox(
                height: mapHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CandyRoadPainter(
                          centers: centers,
                          tint: module.tint,
                        ),
                      ),
                    ),

                    const Positioned(
                      top: 24,
                      left: 28,
                      child: _FloatingCandy(
                        color: AppColors.sun,
                        size: 25,
                      ),
                    ),

                    const Positioned(
                      top: 140,
                      right: 26,
                      child: _FloatingCandy(
                        color: AppColors.berry,
                        size: 20,
                      ),
                    ),

                    const Positioned(
                      top: 292,
                      left: 34,
                      child: _FloatingCandy(
                        color: AppColors.mint,
                        size: 22,
                      ),
                    ),

                    const Positioned(
                      top: 440,
                      right: 40,
                      child: _FloatingCandy(
                        color: AppColors.grape,
                        size: 18,
                      ),
                    ),

                    for (int i = 0; i < activities.length; i++)
                      Positioned(
                        left: centers[i].dx - ((_nodeSize + 36) / 2),
                        top: centers[i].dy - ((_nodeSize + 48) / 2),
                        child: _MapActivityButton(
                          activity: activities[i],
                          index: i,
                          size: _nodeSize,
                          completed: completedIds.contains(activities[i].id),
                          active: i == activeIndex,
                          onTap: () {
                            AudioService.instance.say(
                              activities[i].titleSi.l10n,
                            );

                            final next = i + 1 < activities.length
                                ? activities[i + 1]
                                : null;

                            openActivity(
                              context,
                              activities[i],
                              next: next,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Offset> _buildCenters({
    required int count,
    required double width,
    required double nodeSize,
  }) {
    final minX = nodeSize / 2 + 28;
    final maxX = math.max(minX, width - nodeSize / 2 - 28);

    const pattern = <double>[
      0.50,
      0.72,
      0.56,
      0.28,
      0.42,
      0.70,
      0.54,
      0.25,
      0.48,
      0.73,
    ];

    return List.generate(count, (i) {
      final rawX = width * pattern[i % pattern.length];
      final dx = rawX.clamp(minX, maxX).toDouble();
      final dy = 72.0 + (i * _verticalGap);
      return Offset(dx, dy);
    });
  }
}

class _MapActivityButton extends StatelessWidget {
  final Activity activity;
  final int index;
  final double size;
  final bool completed;
  final bool active;
  final VoidCallback onTap;

  const _MapActivityButton({
    required this.activity,
    required this.index,
    required this.size,
    required this.completed,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = completed
        ? AppColors.achieved
        : active
            ? AppColors.sun
            : AppColors.playful[index % AppColors.playful.length];

    final mascot = Assets.mascots[index % Assets.mascots.length];

    return BlinkingButton(
      enabled: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size + 36,
          height: size + 50,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.28, -0.34),
                        radius: 0.96,
                        colors: [
                          Colors.white,
                          accent.withOpacity(0.94),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white,
                        width: 5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                        BoxShadow(
                          color: accent.withOpacity(0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(11),
                      child: Image(
                        image: AppAssets.image(mascot),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: -13,
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white,
                            Color(0xFFFFF0B5),
                          ],
                        ),
                        border: Border.all(
                          color: accent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.20),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),

                  if (completed)
                    Positioned(
                      top: -4,
                      right: 2,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.achieved,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                  if (active && !completed)
                    Positioned(
                      top: -12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.berry,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 18),

              _DifficultyDots(
                value: activity.difficulty,
                accent: accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyDots extends StatelessWidget {
  final int value;
  final Color accent;

  const _DifficultyDots({
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final safeValue = value.clamp(1, 5).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.76),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < safeValue
                  ? accent
                  : AppColors.inkSoft.withOpacity(0.22),
            ),
          );
        }),
      ),
    );
  }
}

class _CandyRoadPainter extends CustomPainter {
  final List<Offset> centers;
  final Color tint;

  const _CandyRoadPainter({
    required this.centers,
    required this.tint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paintSoftDecorations(canvas, size);

    if (centers.length < 2) return;

    final path = Path()..moveTo(centers.first.dx, centers.first.dy);

    for (int i = 0; i < centers.length - 1; i++) {
      final start = centers[i];
      final end = centers[i + 1];
      final middleY = (start.dy + end.dy) / 2;

      path.cubicTo(
        start.dx,
        middleY,
        end.dx,
        middleY,
        end.dx,
        end.dy,
      );
    }

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final outerPaint = Paint()
      ..color = Colors.white.withOpacity(0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final roadPaint = Paint()
      ..color = const Color(0xFFFFF4C7).withOpacity(0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      path.shift(const Offset(0, 5)),
      shadowPaint,
    );

    canvas.drawPath(path, outerPaint);
    canvas.drawPath(path, roadPaint);

    final dotPaint = Paint()
      ..color = tint.withOpacity(0.50)
      ..style = PaintingStyle.fill;

    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.82)
      ..style = PaintingStyle.fill;

    for (final metric in path.computeMetrics()) {
      for (double d = 10; d < metric.length; d += 27) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent == null) continue;

        canvas.drawCircle(
          tangent.position,
          6.4,
          dotPaint,
        );

        canvas.drawCircle(
          tangent.position.translate(-1.8, -1.8),
          2.3,
          shinePaint,
        );
      }
    }
  }

  void _paintSoftDecorations(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withOpacity(0.20)
      ..style = PaintingStyle.fill;

    final flowerPaint = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 10; i++) {
      final x = i.isEven ? size.width * 0.12 : size.width * 0.84;
      final y = 70.0 + (i * 150);

      canvas.drawCircle(Offset(x, y), 20, cloudPaint);
      canvas.drawCircle(Offset(x + 17, y + 7), 16, cloudPaint);
      canvas.drawCircle(Offset(x - 16, y + 8), 14, cloudPaint);
    }

    for (int i = 0; i < 18; i++) {
      final x = size.width * (0.18 + ((i * 37) % 64) / 100);
      final y = 110.0 + (i * 92);

      canvas.drawCircle(Offset(x, y), 3.2, flowerPaint);
      canvas.drawCircle(Offset(x + 5, y), 3.2, flowerPaint);
      canvas.drawCircle(Offset(x - 5, y), 3.2, flowerPaint);
      canvas.drawCircle(Offset(x, y + 5), 3.2, flowerPaint);
      canvas.drawCircle(Offset(x, y - 5), 3.2, flowerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CandyRoadPainter oldDelegate) {
    return oldDelegate.centers != centers || oldDelegate.tint != tint;
  }
}

class _FloatingCandy extends StatelessWidget {
  final Color color;
  final double size;

  const _FloatingCandy({
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: 0.55,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.32),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                color,
              ],
            ),
            border: Border.all(
              color: Colors.white,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Back button
// -----------------------------------------------------------------------------

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlinkingButton(
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

