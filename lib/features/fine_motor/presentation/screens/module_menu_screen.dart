import 'package:flutter/material.dart';
import '../../core/audio/audio_service.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';
import '../../core/localization/app_localizer.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import 'activity_launcher.dart';

/// A single module's activity menu. Each micro-activity is a big, tappable
/// picture card (image-driven, non-reader friendly). Difficulty rises down the
/// list, so the activities double as a gentle progression path. Tapping a card
/// launches the engine and passes the *following* activity as "next", so the
/// celebration overlay can offer "one more".
class ModuleMenuScreen extends StatelessWidget {
  final StudioModule module;
  const ModuleMenuScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    final activities = module.activities;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset(module.heroAsset, fit: BoxFit.cover)),
          // Soft scrim so the cards read clearly over the busy illustration.
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.28))),
          SafeArea(
            child: Column(
              children: [
                _Header(module: module),
                Expanded(
                  child: GridView.builder(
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
                        AudioService.instance.say(activities[i].titleSi);
                        final next = i + 1 < activities.length ? activities[i + 1] : null;
                        openActivity(context, activities[i], next: next);
                      },
                    ),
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
    );
  }
}

class _Header extends StatelessWidget {
  final StudioModule module;
  const _Header({required this.module});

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
                  colors: [module.tint, module.tint.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(module.icon, color: Colors.white, size: 26),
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
          const SizedBox(width: 10),
          _CircleBtn(
            icon: Icons.volume_up_rounded,
            color: AppColors.mint,
            onTap: () => AudioService.instance.say('සෙල්ලමක් තෝරන්න'),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final int index;
  final VoidCallback onTap;
  const _ActivityCard({required this.activity, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.playful[index % AppColors.playful.length];
    // A friendly mascot rotates per card so each tile feels distinct.
    final mascot = Assets.mascots[index % Assets.mascots.length];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: accent, width: 4),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4)),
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
                  child: Image.asset(mascot, fit: BoxFit.contain),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: accent,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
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
                  // Difficulty shown as dots (visual, not numbers/text).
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
                          color: d < activity.difficulty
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
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
