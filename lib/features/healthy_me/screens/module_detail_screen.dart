import 'package:flutter/material.dart';
import '../models/health_module.dart';
import '../models/health_activity.dart';
import 'activity_player_screen.dart';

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
  void _showLanguageSelectionDialog(BuildContext context, HealthActivity activity) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: const BorderSide(color: Color(0xFFB2DFDB), width: 3),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🗣️✨',
                  style: TextStyle(fontSize: 44),
                ),
                const SizedBox(height: 16),
                const Text(
                  'භාෂාව තෝරන්න\nமொழி தேர்வு செய்யவும்',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D8B6F),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    // Sinhala Option Card
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          _navigateToActivity(context, activity, 'si');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF80CBC4), width: 2.5),
                          ),
                          child: Column(
                            children: [
                              const Text('🇱🇰', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text(
                                'සිංහල',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF004D40),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Tamil Option Card
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          _navigateToActivity(context, activity, 'ta');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF3E0), Color(0xFFFFCC80)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFFB74D), width: 2.5),
                          ),
                          child: Column(
                            children: [
                              const Text('🦚', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text(
                                'தமிழ்',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE65100),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToActivity(BuildContext context, HealthActivity activity, String langCode) {
    Navigator.of(context).push(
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
    // Theme colors matching each module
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
    final themeColor =
        moduleColors[widget.module.id] ?? const Color(0xFF0D8B6F);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.module.sinhalaTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF7F4EA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape =
                MediaQuery.of(context).orientation == Orientation.landscape;

            // Header Card Widget
            final headerCard = Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeColor, themeColor.darken(0.15)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: themeColor.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.module.icon,
                    style: const TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.module.sinhalaTitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.module.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: widget.module.progress,
                      minHeight: 12,
                      backgroundColor: Colors.black.withValues(alpha: 0.15),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.amber),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ප්‍රගතිය: ${(widget.module.progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );

            // Activities List Builder
            Widget buildActivitiesList(EdgeInsets padding) {
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: padding,
                itemCount: widget.module.activities.length,
                itemBuilder: (context, index) {
                  final activity = widget.module.activities[index];
                  final isCompleted = activity.isCompleted;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: InkWell(
                      onTap: () {
                        if (activity.gameData.containsKey('tamil')) {
                          _showLanguageSelectionDialog(context, activity);
                        } else {
                          _navigateToActivity(context, activity, 'si');
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            // Play icon or checkmark
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.play_arrow_rounded,
                                color: isCompleted
                                    ? Colors.green.shade700
                                    : Colors.amber.shade800,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activity.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    activity.description,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right_rounded,
                                color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            if (isLandscape) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left Side: Header Card
                  Container(
                    width: 320,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: SingleChildScrollView(
                      child: headerCard,
                    ),
                  ),
                  // Right Side: Activities List
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(
                                left: 16, right: 16, top: 16, bottom: 8),
                            child: Text(
                              'ක්‍රියාකාරකම්',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          buildActivitiesList(
                              const EdgeInsets.symmetric(horizontal: 16)),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            } else {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      child: headerCard,
                    ),
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Text(
                        'ක්‍රියාකාරකම්',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    buildActivitiesList(
                        const EdgeInsets.symmetric(horizontal: 16)),
                  ],
                ),
              );
            }
          },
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
