import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/health_module.dart';
import '../models/health_activity.dart';
import 'activity_player_screen.dart';
import '../widgets/healthy_header_bar.dart';
import '../../../core/localization/tr.dart';

class ModuleDetailScreen extends StatefulWidget {
  final HealthModule module;
  final VoidCallback onProgressChanged;

  const ModuleDetailScreen({
    required this.module,
    required this.onProgressChanged,
    super.key,
  });

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> {
  Color get _themeColor {
    final Map<String, Color> moduleColors = {
      'handwashing_hero': const Color(0xFF1E88E5),
      'bright_smile': const Color(0xFFFFD54F),
      'healthy_plate': const Color(0xFF43A047),
      'good_manners': const Color(0xFF8E24AA),
      'safe_home': const Color(0xFFFB8C00),
      'medicine_safety': const Color(0xFFE53935),
      'electricity_safety': const Color(0xFF00ACC1),
      'trusted_adult': const Color(0xFF00897B),
      'body_safety': const Color(0xFF5E35B1),
      'mosquito_detective': const Color(0xFF7CB342),
      'road_safety': const Color(0xFF607D8B),
      'fire_safety': const Color(0xFFE65100),
      'active_body': const Color(0xFF558B2F),
      'good_sleep': const Color(0xFF3F51B5),
      'hydration_hero': const Color(0xFF00ACC1),
      'animal_safety': const Color(0xFF6D4C41),
      'eye_care': const Color(0xFFD48F1F),
      'nail_care': const Color(0xFFD81B60),
      'ear_care': const Color(0xFFFFCA28),
      'clean_surroundings': const Color(0xFF2E7D32),
    };
    return moduleColors[widget.module.id] ?? const Color(0xFF0D8B6F);
  }



  void _navigateToActivity(BuildContext context, HealthActivity activity, String langCode) async {
    // Force landscape before showing the screen
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    if (!context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActivityPlayerScreen(
          activity: activity,
          languageCode: langCode,
          onCompleted: () {
            setState(() {});
            widget.onProgressChanged();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _themeColor;

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Gradient background matching module theme
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    themeColor.withOpacity(0.08),
                    const Color(0xFFFDFBF7),
                    const Color(0xFFF5EFE0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          // Custom Bubble background overlay
          Positioned.fill(
            child: CustomPaint(
              painter: BubblePainter(color: themeColor),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.5),
                      child: const BackButton(),
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                final isLandscape =
                    MediaQuery.of(context).orientation == Orientation.landscape;

                // Activities list
                Widget buildActivitiesList(EdgeInsets padding) {
                  // Only show storybooks (removes the 3rd game activity from all modules)
                  final filteredActivities = widget.module.activities
                      .where((a) => a.gameType == HealthGameType.storybook)
                      .toList();

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: padding,
                    itemCount: filteredActivities.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 40),
                    itemBuilder: (context, index) {
                      final activity = filteredActivities[index];

                      return _ActivityCard(
                        key: Key('activity_card_${activity.id}'),
                        activity: activity,
                        themeColor: themeColor,
                        onTap: () {
                          final langCode = Localizations.localeOf(context).languageCode;
                          _navigateToActivity(context, activity, langCode);
                        },
                      );
                    },
                  );
                }

                Widget content;
                if (isLandscape) {
                  content = SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 20, right: 20, top: 24, bottom: 8),
                          child: Text(
                            tr(context, 'ක්‍රියාකාරකම්', ta: 'செயல்பாடுகள்', en: 'Activities'),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: themeColor.darken(0.2),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        buildActivitiesList(
                            const EdgeInsets.symmetric(horizontal: 16)),
                      ],
                    ),
                  );
                } else {
                  content = SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                          child: Text(
                            tr(context, 'ක්‍රියාකාරකම්', ta: 'செயல்பாடுகள்', en: 'Activities'),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: themeColor.darken(0.2),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        buildActivitiesList(
                            const EdgeInsets.symmetric(horizontal: 16)),
                      ],
                    ),
                  );
                }

                // Centering container with maxWidth constraint to prevent stretching on tablets & wide monitors
                return Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    width: double.infinity,
                    child: content,
                  ),
                );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



// ── ActivityCard Component ──────────────────────────────────────────────
class _ActivityCard extends StatefulWidget {
  final HealthActivity activity;
  final Color themeColor;
  final VoidCallback onTap;

  const _ActivityCard({
    super.key,
    required this.activity,
    required this.themeColor,
    required this.onTap,
  });

  @override
  State<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<_ActivityCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  String _getActivityTitle(BuildContext context, HealthActivity activity) {
    final langCode = Localizations.localeOf(context).languageCode;
    String title = activity.title;
    if (langCode == 'en') {
      if (activity.gameData.containsKey('english') &&
          activity.gameData['english'] is Map &&
          activity.gameData['english'].containsKey('title')) {
        title = activity.gameData['english']['title'] as String;
      }
    } else if (langCode == 'ta') {
      if (activity.gameData.containsKey('tamil') &&
          activity.gameData['tamil'] is Map &&
          activity.gameData['tamil'].containsKey('title')) {
        title = activity.gameData['tamil']['title'] as String;
      }
    }
    return title;
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.activity.isCompleted;

    return GestureDetector(
      onTapDown: (_) => _anim.reverse(),
      onTapUp: (_) => _anim.forward(),
      onTapCancel: () => _anim.forward(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _anim,
        child: Card(
          elevation: 4,
          margin: EdgeInsets.zero,
          shadowColor: widget.themeColor.withOpacity(0.18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isCompleted ? Colors.green.shade200 : widget.themeColor.withOpacity(0.15),
              width: 2,
            ),
          ),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.25, // Each card takes 25% of screen height
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background Image or Default Icon
                if (widget.activity.id == 'handwash_storybook' || 
                    widget.activity.id == 'handwash_dirty_hands_storybook' || 
                    widget.activity.id == 'handwash_steps_sequence' ||
                    widget.activity.id == 'brush_teeth_storybook' ||
                    widget.activity.id == 'brush_teeth_dentist_storybook' ||
                    widget.activity.id == 'healthy_food_storybook' ||
                    widget.activity.id == 'healthy_food_fruits_storybook' ||
                    widget.activity.id == 'good_manners_storybook' ||
                    widget.activity.id == 'good_manners_sharing_storybook' ||
                    widget.activity.id == 'safe_home_storybook' ||
                    widget.activity.id == 'safe_home_knife_storybook' ||
                    widget.activity.id == 'medicine_safety_storybook' ||
                    widget.activity.id == 'medicine_safety_syrup_storybook' ||
                    widget.activity.id == 'electricity_safety_storybook' ||
                    widget.activity.id == 'electricity_safety_wire_storybook' ||
                    widget.activity.id == 'trusted_adult_storybook' ||
                    widget.activity.id == 'trusted_adult_strangers_storybook' ||
                    widget.activity.id == 'body_safety_storybook' ||
                    widget.activity.id == 'body_safety_secrets_storybook' ||
                    widget.activity.id == 'mosquito_detective_storybook' ||
                    widget.activity.id == 'mosquito_detective_flowerpot_storybook' ||
                    widget.activity.id == 'road_safety_zebra_storybook' ||
                    widget.activity.id == 'road_safety_lights_storybook' ||
                    widget.activity.id == 'fire_safety_matches_storybook' ||
                    widget.activity.id == 'fire_safety_hot_stove_storybook' ||
                    widget.activity.id == 'active_body_screen_time_storybook' ||
                    widget.activity.id == 'active_body_outdoor_play_storybook' ||
                    widget.activity.id == 'good_sleep_early_storybook' ||
                    widget.activity.id == 'good_sleep_screens_storybook' ||
                    widget.activity.id == 'hydration_hero_sodas_storybook' ||
                    widget.activity.id == 'hydration_hero_importance_storybook' ||
                    widget.activity.id == 'animal_safety_dogs_storybook' ||
                    widget.activity.id == 'animal_safety_cats_storybook' ||
                    widget.activity.id == 'eye_care_rubbing_storybook' ||
                    widget.activity.id == 'eye_care_light_storybook' ||
                    widget.activity.id == 'nail_care_cutting_storybook' ||
                    widget.activity.id == 'nail_care_biting_storybook' ||
                    widget.activity.id == 'ear_care_safe_storybook' ||
                    widget.activity.id == 'ear_care_loud_sounds_storybook' ||
                    widget.activity.id == 'clean_surroundings_toys_storybook')
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      widget.activity.id == 'handwash_storybook' 
                          ? 'assets/images/healthy_me/handwashing/clean_bunny.png' 
                          : widget.activity.id == 'handwash_dirty_hands_storybook'
                              ? 'assets/images/healthy_me/handwashing/dirty_hands_bunny.png'
                              : widget.activity.id == 'brush_teeth_storybook'
                                  ? 'assets/images/healthy_me/bright_smile/lazy_lion.png'
                                  : widget.activity.id == 'brush_teeth_dentist_storybook'
                                      ? 'assets/images/healthy_me/bright_smile/dentist_bunny.png'
                                      : widget.activity.id == 'healthy_food_storybook'
                                          ? 'assets/images/healthy_me/healthy_food/bloated_mouse.png'
                                          : widget.activity.id == 'healthy_food_fruits_storybook'
                                              ? 'assets/images/healthy_me/healthy_food/fruit_monkey.png'
                                              : widget.activity.id == 'good_manners_storybook'
                                                  ? 'assets/images/healthy_me/good_manners/choking_monkey.png'
                                                  : widget.activity.id == 'good_manners_sharing_storybook'
                                                      ? 'assets/images/healthy_me/good_manners/sharing_squirrel.png'
                                                      : widget.activity.id == 'safe_home_storybook'
                                                          ? 'assets/images/healthy_me/safe_home/naughty_squirrel.png'
                                                          : widget.activity.id == 'safe_home_knife_storybook'
                                                              ? 'assets/images/healthy_me/safe_home/curious_kitten.png'
                                                              : widget.activity.id == 'medicine_safety_storybook'
                                                                  ? 'assets/images/healthy_me/medicine_safety/colorful_pills.png'
                                                                  : widget.activity.id == 'medicine_safety_syrup_storybook'
                                                                      ? 'assets/images/healthy_me/medicine_safety/syrup_deer.png'
                                                                      : widget.activity.id == 'electricity_safety_storybook'
                                                                          ? 'assets/images/healthy_me/electricity_safety/kitten_switch.png'
                                                                          : widget.activity.id == 'electricity_safety_wire_storybook'
                                                                              ? 'assets/images/healthy_me/electricity_safety/bird_wire.png'
                                                                              : widget.activity.id == 'trusted_adult_storybook'
                                                                                  ? 'assets/images/healthy_me/trusted_adult/lost_chick.png'
                                                                                  : widget.activity.id == 'trusted_adult_strangers_storybook'
                                                                                      ? 'assets/images/healthy_me/trusted_adult/refusing_bunny.png'
                                                                                      : widget.activity.id == 'body_safety_storybook'
                                                                                          ? 'assets/images/healthy_me/body_safety/bear_shield.png'
                                                                                          : widget.activity.id == 'body_safety_secrets_storybook'
                                                                                              ? 'assets/images/healthy_me/body_safety/bunny_whisper.png'
                                                                                              : widget.activity.id == 'mosquito_detective_storybook'
                                                                                                  ? 'assets/images/healthy_me/mosquito_detective/detective_bird.png'
                                                                                                  : widget.activity.id == 'mosquito_detective_flowerpot_storybook'
                                                                                                      ? 'assets/images/healthy_me/mosquito_detective/ant_flowerpot.png'
                                                                                                      : widget.activity.id == 'road_safety_zebra_storybook'
                                                                                                          ? 'assets/images/healthy_me/road_safety/panda_zebra.png'
                                                                                                          : widget.activity.id == 'road_safety_lights_storybook'
                                                                                                              ? 'assets/images/healthy_me/road_safety/bunny_traffic.png'
                                                                                                              : widget.activity.id == 'fire_safety_matches_storybook'
                                                                                                                  ? 'assets/images/healthy_me/fire_safety/kitten_match.png'
                                                                                                                  : widget.activity.id == 'fire_safety_hot_stove_storybook'
                                                                                                                      ? 'assets/images/healthy_me/fire_safety/mouse_stove.png'
                                                                                                                      : widget.activity.id == 'active_body_screen_time_storybook'
                                                                                                                          ? 'assets/images/healthy_me/active_body/tired_bunny.png'
                                                                                                                          : widget.activity.id == 'active_body_outdoor_play_storybook'
                                                                                                                              ? 'assets/images/healthy_me/active_body/lion_ball.png'
                                                                                                                              : widget.activity.id == 'good_sleep_early_storybook'
                                                                                                                                  ? 'assets/images/healthy_me/good_sleep/sleepy_owl.png'
                                                                                                                                  : widget.activity.id == 'good_sleep_screens_storybook'
                                                                                                                                      ? 'assets/images/healthy_me/good_sleep/sleeping_bear.png'
                                                                                                                                      : widget.activity.id == 'hydration_hero_sodas_storybook'
                                                                                                                                          ? 'assets/images/healthy_me/hydration_hero/deer_soda.png'
                                                                                                                                          : widget.activity.id == 'hydration_hero_importance_storybook'
                                                                                                                                              ? 'assets/images/healthy_me/hydration_hero/thirsty_camel.png'
                                                                                                                                              : widget.activity.id == 'animal_safety_dogs_storybook'
                                                                                                                                                  ? 'assets/images/healthy_me/animal_safety/squirrel_dog.png'
                                                                                                                                                  : widget.activity.id == 'animal_safety_cats_storybook'
                                                                                                                                                      ? 'assets/images/healthy_me/animal_safety/kitty_wildcat.png'
                                                                                                                                                      : widget.activity.id == 'eye_care_rubbing_storybook'
                                                                                                                                                          ? 'assets/images/healthy_me/eye_care/monkey_eyes.png'
                                                                                                                                                          : widget.activity.id == 'eye_care_light_storybook'
                                                                                                                                                              ? 'assets/images/healthy_me/eye_care/kitten_dark.png'
                                                                                                                                                              : widget.activity.id == 'nail_care_cutting_storybook'
                                                                                                                                                                  ? 'assets/images/healthy_me/nail_care/bird_nails.png'
                                                                                                                                                                  : widget.activity.id == 'nail_care_biting_storybook'
                                                                                                                                                                      ? 'assets/images/healthy_me/nail_care/panda_nails.png'
                                                                                                                                                                      : widget.activity.id == 'ear_care_safe_storybook'
                                                                                                                                                                          ? 'assets/images/healthy_me/ear_care/mouse_ear.png'
                                                                                                                                                                          : widget.activity.id == 'ear_care_loud_sounds_storybook'
                                                                                                                                                                              ? 'assets/images/healthy_me/ear_care/bear_headphones.png'
                                                                                                                                                                              : widget.activity.id == 'clean_surroundings_toys_storybook'
                                                                                                                                                                                  ? 'assets/images/healthy_me/clean_surroundings/bird_messy.png'
                                                                                                                                                                                  : 'assets/images/healthy_me/handwashing/handwash_steps.jpg',
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Center(
                    child: Icon(
                      key: Key('activity_icon_${widget.activity.id}'),
                      isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.play_arrow_rounded,
                      color: widget.themeColor.withOpacity(0.3),
                      size: 80,
                    ),
                  ),

                // Text Overlay at the bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            _getActivityTitle(context, widget.activity)
                                .replaceAll('කතන්දරය: ', '')
                                .replaceAll('ක්‍රියාකාරකම: ', '')
                                .replaceAll('Story: ', '')
                                .replaceAll('Activity: ', '')
                                .replaceAll('கதை: ', '')
                                .replaceAll('செயல்பாடு: ', '')
                                .replaceAll('🐰', '')
                                .replaceAll('🤢', '')
                                .replaceAll('🧼', '')
                                .replaceAll('🦁', '')
                                .replaceAll('🥕', '')
                                .replaceAll('🐭', '')
                                .replaceAll('🍌', '')
                                .replaceAll('🐒', '')
                                .replaceAll('🐿️', '')
                                .replaceAll('🐱', '')
                                .replaceAll('💊', '')
                                .replaceAll('🦌', '')
                                .replaceAll('⚡', '')
                                .replaceAll('🦅', '')
                                .replaceAll('🐥', '')
                                .replaceAll('🍬', '')
                                .replaceAll('🛡️', '')
                                .replaceAll('👩', '')
                                .replaceAll('🐦', '')
                                .replaceAll('🐜', '')
                                .replaceAll('🐼', '')
                                .replaceAll('🦉', '')
                                .replaceAll('🐪', '')
                                .replaceAll('🐻', '')
                                .replaceAll('🦠', '')
                                .trim(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension _ColorDarken on Color {
  Color darken([double amount = 0.2]) {
    assert(amount >= 0 && amount <= 1);
    final hsv = HSVColor.fromColor(this);
    final darkenedValue = (hsv.value - amount).clamp(0.0, 1.0);
    return hsv.withValue(darkenedValue).toColor();
  }
}

// ── BubblePainter ───────────────────────────────────────────────────────────
class BubblePainter extends CustomPainter {
  final Color color;
  BubblePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.2), 40, paint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.15), 65, paint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.7), 35, paint);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.85), 55, paint);
    canvas.drawCircle(Offset(size.width * 0.05, size.height * 0.6), 25, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.4), 20, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
