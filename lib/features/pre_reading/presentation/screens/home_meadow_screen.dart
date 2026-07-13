import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:early_learning_flutter_app/core/assets/app_assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/module_menu_screen.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/screens/level_select_screen.dart';

// /// The pre-reading launch pad. Mirrors the main home screen: instead of a
// /// vertical list of text-heavy cards, modules are shown as a grid of chunky,
// /// colourful tiles that gently float and squish when tapped. Each tile carries
// /// only its picture and a short title, so a pre-reader can choose by image
// /// rather than by reading a paragraph.
// class HomeMeadowScreen extends StatelessWidget {
//   const HomeMeadowScreen({super.key, required this.level});

//   final AgeLevel level;

//   @override
//   Widget build(BuildContext context) {
//     final language = EvidenceService.instance.selectedLanguage ?? AppLanguage.sinhala;
//     final modules = AppContent.modules
//         .where((module) => module.activities.any((activity) => activity.supports(level)))
//         .toList();

//     return GradientScaffold(
//       backgroundAsset: level == AgeLevel.nursery ? ImgAssets.uiMeadow1 : ImgAssets.uiMeadow2,
//       darkScrim: .10,
//       child: Stack(
//         children: [
//           Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.only(top: 48),
//                 child: MascotHeader(
//                   title: L.pick(
//                     'අපි මොන ක්‍රීඩාවෙන් පටන් ගමුද?',
//                     'எந்த விளையாட்டில் தொடங்கலாம்?',
//                     'Which activity shall we start with?',
//                   ),
//                   subtitle: level.subtitle(language),
//                   asset: level == AgeLevel.nursery ? ImgAssets.uiRabbit : ImgAssets.uiElephant,
//                 ),
//               ),
//               Expanded(
//                 child: GridView.builder(
//                   padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
//                   physics: const BouncingScrollPhysics(),
//                   gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//                     maxCrossAxisExtent: 220,
//                     childAspectRatio: .82,
//                     crossAxisSpacing: 16,
//                     mainAxisSpacing: 16,
//                   ),
//                   itemCount: modules.length,
//                   itemBuilder: (context, i) => _ModuleTile(
//                     module: modules[i],
//                     level: level,
//                     delayMs: i * 90,
//                     phase: i * .6,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 6,
//             left: 10,
//             child: CircleIconButton(
//               icon: Icons.arrow_back_rounded,
//               color: AppColors.berry,
//               onTap: () => Navigator.of(context).maybePop(),
//               size: 52,
//               tooltip: 'Back',
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// A chunky, colourful module tile that floats gently forever, scales in on
// /// first appearance and squishes when a small finger presses it.
// class _ModuleTile extends StatefulWidget {
//   const _ModuleTile({
//     required this.module,
//     required this.level,
//     required this.delayMs,
//     required this.phase,
//   });

//   final LearningModule module;
//   final AgeLevel level;

//   /// Entrance stagger so tiles pop in one after another.
//   final int delayMs;

//   /// Phase offset so tiles don't all bob in unison.
//   final double phase;

//   @override
//   State<_ModuleTile> createState() => _ModuleTileState();
// }

// class _ModuleTileState extends State<_ModuleTile> with TickerProviderStateMixin {
//   late final AnimationController _float = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 2600),
//   )..repeat(reverse: true);

//   late final AnimationController _enter = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 520),
//   );

//   bool _pressed = false;

//   @override
//   void initState() {
//     super.initState();
//     Future.delayed(Duration(milliseconds: widget.delayMs), () {
//       if (mounted) _enter.forward();
//     });
//   }

//   @override
//   void dispose() {
//     _float.dispose();
//     _enter.dispose();
//     super.dispose();
//   }

//   /// A slightly darker shade of [c] for the bottom of the tile gradient.
//   Color _darken(Color c, [double amount = .18]) {
//     final hsl = HSLColor.fromColor(c);
//     return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
//   }

//   void _open() {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => ModuleMenuScreen(module: widget.module, level: widget.level),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final module = widget.module;
//     final base = module.color;
//     final deep = _darken(base);
//     final enter = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);

//     return AnimatedBuilder(
//       animation: Listenable.merge([_float, _enter]),
//       builder: (context, child) {
//         final t = Curves.easeInOut.transform(_float.value);
//         final dy = math.sin((t + widget.phase) * math.pi * 2) * 4;
//         final scale = (_pressed ? 0.93 : 1.0) * enter.value.clamp(0.0, 1.0);
//         return Opacity(
//           opacity: _enter.value.clamp(0.0, 1.0),
//           child: Transform.translate(
//             offset: Offset(0, dy),
//             child: Transform.scale(scale: scale, child: child),
//           ),
//         );
//       },
//       child: GestureDetector(
//         onTapDown: (_) => setState(() => _pressed = true),
//         onTapUp: (_) => setState(() => _pressed = false),
//         onTapCancel: () => setState(() => _pressed = false),
//         onTap: _open,
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [base, deep],
//             ),
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: Colors.white.withOpacity(.6), width: 3),
//             boxShadow: [
//               BoxShadow(
//                 color: deep.withOpacity(.45),
//                 blurRadius: 18,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               // Picture panel — image only, so a pre-reader picks by picture.
//               Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.all(10),
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(.22),
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: Image(
//                     image: AppAssets.image(module.heroAsset),
//                     fit: BoxFit.contain,
//                     width: double.infinity,
//                     height: double.infinity,
//                   ),
//                 ),
//               ),
//               // Short title only — no paragraph, so a pre-reader picks by picture.
//               Padding(
//                 padding: const EdgeInsets.only(left: 10, right: 10, bottom: 12),
//                 child: Text(
//                   L.v(module.titleSi),
//                   textAlign: TextAlign.center,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 15,
//                     fontWeight: FontWeight.w900,
//                     height: 1.1,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }







class HomeMeadowScreen extends StatelessWidget {
  const HomeMeadowScreen({
    super.key,
    required this.level,
  });

  final AgeLevel level;

  Future<void> _backToLevelScreen(BuildContext context) async {
    await EvidenceService.instance.clearSelectedLevel();

    if (!context.mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LevelSelectScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language =
        EvidenceService.instance.selectedLanguage ?? AppLanguage.sinhala;

    final modules = AppContent.modules
        .where(
          (module) => module.activities.any(
            (activity) => activity.supports(level),
          ),
        )
        .toList();

    return GradientScaffold(
      backgroundAsset: level == AgeLevel.nursery
          ? ImgAssets.uiMeadow1
          : ImgAssets.uiMeadow2,
      darkScrim: .10,
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: MascotHeader(
                  title: L.pick(
                    'අපි මොන ක්‍රීඩාවෙන් පටන් ගමුද?',
                    'எந்த விளையாட்டில் தொடங்கலாம்?',
                    'Which activity shall we start with?',
                  ),
                  subtitle: level.subtitle(language),
                  asset: level == AgeLevel.nursery
                      ? ImgAssets.uiRabbit
                      : ImgAssets.uiElephant,
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    22,
                  ),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: .82,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: modules.length,
                  itemBuilder: (context, index) {
                    return _ModuleTile(
                      module: modules[index],
                      level: level,
                      delayMs: index * 90,
                      phase: index * .6,
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            top: 6,
            left: 10,
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              color: AppColors.berry,
              onTap: () => _backToLevelScreen(context),
              size: 52,
              tooltip: 'Back',
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatefulWidget {
  const _ModuleTile({
    required this.module,
    required this.level,
    required this.delayMs,
    required this.phase,
  });

  final LearningModule module;
  final AgeLevel level;
  final int delayMs;
  final double phase;

  @override
  State<_ModuleTile> createState() => _ModuleTileState();
}

class _ModuleTileState extends State<_ModuleTile>
    with TickerProviderStateMixin {
  late final AnimationController _floatController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  late final AnimationController _entranceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  bool _pressed = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(
      Duration(milliseconds: widget.delayMs),
      () {
        if (mounted) {
          _entranceController.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Color _darken(
    Color color, [
    double amount = .18,
  ]) {
    final hslColor = HSLColor.fromColor(color);

    return hslColor
        .withLightness(
          (hslColor.lightness - amount).clamp(
            0.0,
            1.0,
          ),
        )
        .toColor();
  }

  void _openModule() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ModuleMenuScreen(
          module: widget.module,
          level: widget.level,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final baseColor = module.color;
    final darkColor = _darken(baseColor);

    final entranceAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutBack,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([
        _floatController,
        _entranceController,
      ]),
      builder: (context, child) {
        final animationValue = Curves.easeInOut.transform(
          _floatController.value,
        );

        final verticalPosition = math.sin(
              (animationValue + widget.phase) * math.pi * 2,
            ) *
            4;

        final scale = (_pressed ? 0.93 : 1.0) *
            entranceAnimation.value.clamp(
              0.0,
              1.0,
            );

        return Opacity(
          opacity: _entranceController.value.clamp(
            0.0,
            1.0,
          ),
          child: Transform.translate(
            offset: Offset(
              0,
              verticalPosition,
            ),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _pressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _pressed = false;
          });
        },
        onTapCancel: () {
          setState(() {
            _pressed = false;
          });
        },
        onTap: _openModule,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseColor,
                darkColor,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(.6),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: darkColor.withOpacity(.45),
                blurRadius: 18,
                offset: const Offset(
                  0,
                  10,
                ),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image(
                    image: AppAssets.image(
                      module.heroAsset,
                    ),
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                  bottom: 12,
                ),
                child: Text(
                  L.v(module.titleSi),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
