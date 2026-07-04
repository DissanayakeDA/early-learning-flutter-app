import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/health_module.dart';
import '../models/health_activity.dart';
import 'activity_player_screen.dart';
import '../../../core/localization/tr.dart';
import '../../../core/assets/app_assets.dart';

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
  @override
  void initState() {
    super.initState();
    // Force landscape and block auto-rotate for this screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Reset to portrait only, blocking auto-rotate globally
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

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
          // Shared app background
          Positioned.fill(
            child: Image(
              image: AppAssets.image('assets/images/background/main_bg.jpg'),
              fit: BoxFit.cover,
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
                      backgroundColor: Colors.white.withValues(alpha: 0.5),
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
                Widget buildActivitiesList(EdgeInsets padding, {bool grid = false}) {
                  // Only show storybooks (sequence/sorting/scenario activities are hidden)
                  final filteredActivities = widget.module.activities
                      .where((a) => a.gameType == HealthGameType.storybook)
                      .toList();

                  Widget buildCard(int index) {
                    final activity = filteredActivities[index];
                    final card = _ActivityCard(
                      key: Key('activity_card_${activity.id}'),
                      activity: activity,
                      themeColor: themeColor,
                      onTap: () {
                        final langCode = Localizations.localeOf(context).languageCode;
                        _navigateToActivity(context, activity, langCode);
                      },
                    );
                    if (grid) return card;
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.25,
                      child: card,
                    );
                  }

                  if (grid) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: padding,
                      itemCount: filteredActivities.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 1.5,
                      ),
                      itemBuilder: (context, index) => buildCard(index),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: padding,
                    itemCount: filteredActivities.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 40),
                    itemBuilder: (context, index) => buildCard(index),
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
                            const EdgeInsets.symmetric(horizontal: 16),
                            grid: true),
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
                            const EdgeInsets.symmetric(horizontal: 16),
                            grid: true),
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

  String? _getActivityCoverImage(HealthActivity activity) {
    final Map<String, String> covers = {
      'handwash_storybook': 'assets/images/healthy_me/handwashing/clean_bunny.png',
      'handwash_dirty_hands_storybook': 'assets/images/healthy_me/handwashing/dirty_hands_bunny.png',
      'handwash_steps_sequence': 'assets/images/healthy_me/handwashing/handwash_steps.jpg',
      'brush_teeth_storybook': 'assets/images/healthy_me/bright_smile/lazy_lion.png',
      'brush_teeth_dentist_storybook': 'assets/images/healthy_me/bright_smile/dentist_bunny.png',
      'healthy_food_storybook': 'assets/images/healthy_me/healthy_food/bloated_mouse.png',
      'healthy_food_fruits_storybook': 'assets/images/healthy_me/healthy_food/fruit_monkey.png',
      'good_manners_storybook': 'assets/images/healthy_me/good_manners/choking_monkey.png',
      'good_manners_sharing_storybook': 'assets/images/healthy_me/good_manners/sharing_squirrel.png',
      'safe_home_storybook': 'assets/images/healthy_me/safe_home/naughty_squirrel.png',
      'safe_home_knife_storybook': 'assets/images/healthy_me/safe_home/curious_kitten.png',
      'medicine_safety_storybook': 'assets/images/healthy_me/medicine_safety/colorful_pills.png',
      'medicine_safety_syrup_storybook': 'assets/images/healthy_me/medicine_safety/syrup_deer.png',
      'electricity_safety_storybook': 'assets/images/healthy_me/electricity_safety/kitten_switch.png',
      'electricity_safety_wire_storybook': 'assets/images/healthy_me/electricity_safety/bird_wire.png',
      'trusted_adult_storybook': 'assets/images/healthy_me/trusted_adult/lost_chick.png',
      'trusted_adult_strangers_storybook': 'assets/images/healthy_me/trusted_adult/refusing_bunny.png',
      'body_safety_storybook': 'assets/images/healthy_me/body_safety/bear_shield.png',
      'body_safety_secrets_storybook': 'assets/images/healthy_me/body_safety/bunny_whisper.png',
      'mosquito_detective_storybook': 'assets/images/healthy_me/mosquito_detective/detective_bird.png',
      'mosquito_detective_flowerpot_storybook': 'assets/images/healthy_me/mosquito_detective/ant_flowerpot.png',
      'road_safety_zebra_storybook': 'assets/images/healthy_me/road_safety/panda_zebra.png',
      'road_safety_lights_storybook': 'assets/images/healthy_me/road_safety/bunny_traffic.png',
      'fire_safety_matches_storybook': 'assets/images/healthy_me/fire_safety/kitten_match.png',
      'fire_safety_hot_stove_storybook': 'assets/images/healthy_me/fire_safety/mouse_stove.png',
      'active_body_screen_time_storybook': 'assets/images/healthy_me/active_body/tired_bunny.png',
      'active_body_outdoor_play_storybook': 'assets/images/healthy_me/active_body/lion_ball.png',
      'good_sleep_early_storybook': 'assets/images/healthy_me/good_sleep/sleepy_owl.png',
      'good_sleep_screens_storybook': 'assets/images/healthy_me/good_sleep/sleeping_bear.png',
      'hydration_hero_sodas_storybook': 'assets/images/healthy_me/hydration_hero/deer_soda.png',
      'hydration_hero_importance_storybook': 'assets/images/healthy_me/hydration_hero/thirsty_camel.png',
      'animal_safety_dogs_storybook': 'assets/images/healthy_me/animal_safety/squirrel_dog.png',
      'animal_safety_cats_storybook': 'assets/images/healthy_me/animal_safety/kitty_wildcat.png',
      'eye_care_rubbing_storybook': 'assets/images/healthy_me/eye_care/monkey_eyes.png',
      'eye_care_light_storybook': 'assets/images/healthy_me/eye_care/kitten_dark.png',
      'nail_care_cutting_storybook': 'assets/images/healthy_me/nail_care/bird_nails.png',
      'nail_care_biting_storybook': 'assets/images/healthy_me/nail_care/panda_nails.png',
      'ear_care_safe_storybook': 'assets/images/healthy_me/ear_care/mouse_ear.png',
      'ear_care_loud_sounds_storybook': 'assets/images/healthy_me/ear_care/bear_headphones.png',
      'clean_surroundings_toys_storybook': 'assets/images/healthy_me/clean_surroundings/bird_messy.png',
      'clean_surroundings_garbage_storybook': 'assets/images/healthy_me/clean_surroundings/monkey_garbage.png',
      'sneeze_safe_storybook': 'assets/images/healthy_me/sneeze_safe/bear_cough.png',
      'sneeze_safe_wash_hands_storybook': 'assets/images/healthy_me/sneeze_safe/puppy_wash_hands.png',
      'spit_safety_germ_storybook': 'assets/images/healthy_me/spit_safety/spit_germ.png',
      'spit_safety_friend_storybook': 'assets/images/healthy_me/spit_safety/friend_badge.png',
      'clean_belongings_storybook': 'assets/images/healthy_me/clean_belongings/monkey_broken_toy.png',
      'clean_belongings_books_storybook': 'assets/images/healthy_me/clean_belongings/kitten_torn_book.png',
      'clean_room_storybook': 'assets/images/healthy_me/clean_room/bunny_cleaning_room.png',
      'clean_room_bugs_storybook': 'assets/images/healthy_me/clean_room/pig_room_ants.png',
      'garbage_disposal_storybook': 'assets/images/healthy_me/garbage_disposal/elephant_garbage.png',
      'garbage_disposal_pond_storybook': 'assets/images/healthy_me/garbage_disposal/duck_pond_cleanup.png',
    };
    return covers[activity.id];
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
          shadowColor: widget.themeColor.withValues(alpha: 0.18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isCompleted ? Colors.green.shade200 : widget.themeColor.withValues(alpha: 0.15),
              width: 2,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Cover Image or Default Icon
                Builder(
                  builder: (context) {
                    final coverImage = _getActivityCoverImage(widget.activity);
                    if (coverImage != null) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image(image: AppAssets.image(
                          coverImage),
                          fit: BoxFit.cover,
                        ),
                      );
                    } else {
                      return Center(
                        child: Icon(
                          key: Key('activity_icon_${widget.activity.id}'),
                          isCompleted
                              ? Icons.check_circle_outline_rounded
                              : Icons.play_arrow_rounded,
                          color: widget.themeColor.withValues(alpha: 0.3),
                          size: 80,
                        ),
                      );
                    }
                  },
                ),

                // 3D glass play badge
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.55),
                                Colors.white.withValues(alpha: 0.18),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.7),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                            shadows: [
                              Shadow(
                                color: Color(0x66000000),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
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

