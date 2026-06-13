import 'package:flutter/material.dart';
import 'data/healthy_me_data.dart';
import 'models/health_module.dart';
import 'screens/module_detail_screen.dart';

class HealthyMeQuestMapScreen extends StatefulWidget {
  const HealthyMeQuestMapScreen({super.key});

  @override
  State<HealthyMeQuestMapScreen> createState() =>
      _HealthyMeQuestMapScreenState();
}

class _HealthyMeQuestMapScreenState extends State<HealthyMeQuestMapScreen> {
  late List<HealthModule> _modules;

  @override
  void initState() {
    super.initState();
    _modules = healthyMeModules;
  }

  void _onModuleTap(HealthModule module) {
    if (module.isLocked) {
      _showParentGate(module);
    } else {
      _navigateToModule(module);
    }
  }

  void _navigateToModule(HealthModule module) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ModuleDetailScreen(
          module: module,
          onProgressChanged: () {
            setState(() {});
          },
        ),
      ),
    );
  }

  void _showParentGate(HealthModule module) {
    // A simple math puzzle parents can solve but young kids can't.
    const num1 = 12;
    const num2 = 8;
    const correctAnswer = num1 + num2;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            '🔒 මව්පියන් සඳහා පමණයි',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'මෙම කොටස විවෘත කිරීමට පහත ගණිත ගැටලුව විසඳන්න:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                '$num1 + $num2 = ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D8B6F)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'පිළිතුර මෙතන ලියන්න',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('අවලංගු කරන්න'),
            ),
            ElevatedButton(
              onPressed: () {
                final ans = int.tryParse(textController.text);
                if (ans == correctAnswer) {
                  Navigator.of(context).pop();
                  // Unlock module
                  setState(() {
                    final index = _modules.indexWhere((m) => m.id == module.id);
                    if (index != -1) {
                      _modules[index] = HealthModule(
                        id: module.id,
                        title: module.title,
                        sinhalaTitle: module.sinhalaTitle,
                        icon: module.icon,
                        description: module.description,
                        activities: module.activities,
                        isLocked: false,
                      );
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('ශරීර ආරක්ෂාව කොටස සාර්ථකව විවෘත විය!')),
                  );
                  _navigateToModule(
                      _modules.firstWhere((m) => m.id == module.id));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('වැරදි පිළිතුරකි! නැවත උත්සාහ කරන්න.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D8B6F),
                foregroundColor: Colors.white,
              ),
              child: const Text('තහවුරු කරන්න'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculate overall progress
    int totalActivities = 0;
    int completedActivities = 0;
    for (var m in _modules) {
      totalActivities += m.activities.length;
      completedActivities += m.activities.where((a) => a.isCompleted).length;
    }
    final overallProgress =
        totalActivities > 0 ? completedActivities / totalActivities : 0.0;

    // Colorful child-friendly themes for each module
    final Map<String, _ModuleTheme> moduleThemes = {
      'handwashing_hero': _ModuleTheme(
          bgColor: const Color(0xFFE3F2FD),
          accentColor: const Color(0xFF1E88E5)), // Blue/clean
      'bright_smile': _ModuleTheme(
          bgColor: const Color(0xFFFFFDF0),
          accentColor: const Color(0xFFFFD54F)), // Softer yellow/shiny
      'healthy_plate': _ModuleTheme(
          bgColor: const Color(0xFFE8F5E9),
          accentColor: const Color(0xFF43A047)), // Green/fresh
      'good_manners': _ModuleTheme(
          bgColor: const Color(0xFFF3E5F5),
          accentColor: const Color(0xFF8E24AA)), // Purple/polite
      'safe_home': _ModuleTheme(
          bgColor: const Color(0xFFFFF3E0),
          accentColor: const Color(0xFFFB8C00)), // Orange/warm
      'medicine_safety': _ModuleTheme(
          bgColor: const Color(0xFFFFEBEE),
          accentColor: const Color(0xFFE53935)), // Red/safety
      'electricity_safety': _ModuleTheme(
          bgColor: const Color(0xFFE0F7FA),
          accentColor: const Color(0xFF00ACC1)), // Cyan/electricity
      'trusted_adult': _ModuleTheme(
          bgColor: const Color(0xFFE0F2F1),
          accentColor: const Color(0xFF00897B)), // Teal/trust
      'body_safety': _ModuleTheme(
          bgColor: const Color(0xFFF3E5F5),
          accentColor: const Color(0xFF5E35B1)), // Indigo/body rights
      'mosquito_detective': _ModuleTheme(
          bgColor: const Color(0xFFF1F8E9),
          accentColor: const Color(0xFF7CB342)), // Lime/detective
      'road_safety': _ModuleTheme(
          bgColor: const Color(0xFFECEFF1),
          accentColor: const Color(0xFF607D8B)), // Slate grey/traffic
      'fire_safety': _ModuleTheme(
          bgColor: const Color(0xFFFFF3E0),
          accentColor: const Color(0xFFE65100)), // Orange/fire warning
      'active_body': _ModuleTheme(
          bgColor: const Color(0xFFF1F8E9),
          accentColor: const Color(0xFF558B2F)), // Green/run
      'good_sleep': _ModuleTheme(
          bgColor: const Color(0xFFE8EAF6),
          accentColor: const Color(0xFF3F51B5)), // Deep indigo/sleep
      'hydration_hero': _ModuleTheme(
          bgColor: const Color(0xFFE0F7FA),
          accentColor: const Color(0xFF00ACC1)), // Cyan/water
      'animal_safety': _ModuleTheme(
          bgColor: const Color(0xFFEFEBE9),
          accentColor: const Color(0xFF6D4C41)), // Brown/animals
      'eye_care': _ModuleTheme(
          bgColor: const Color(0xFFF9F0DA),
          accentColor: const Color(0xFFD48F1F)), // Gold/amber
      'nail_care': _ModuleTheme(
          bgColor: const Color(0xFFFCE4EC),
          accentColor: const Color(0xFFD81B60)), // Pink/nails
      'ear_care': _ModuleTheme(
          bgColor: const Color(0xFFFFFDF0),
          accentColor: const Color(0xFFFFD54F)), // Softer yellow/ears
      'clean_surroundings': _ModuleTheme(
          bgColor: const Color(0xFFE8F5E9),
          accentColor: const Color(0xFF2E7D32)), // Green/cleanliness
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'සුවෙන් සිටිමු 🌟',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F4EA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape =
                MediaQuery.of(context).orientation == Orientation.landscape;

            // Progress Card Widget
            final progressCard = Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF3), // Softer warm cream background
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: const Color(0xFFFFE082),
                    width: 3.5), // Softer, lighter amber border
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFE082).withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🐰', style: TextStyle(fontSize: 54)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'ආයුබෝවන් පැටියෝ! 🌟',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF795548), // Playful brown text
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'අපි සෙල්ලම් කරමින් නීරෝගීව හා ආරක්ෂිතව ඉන්න හැටි ඉගෙන ගනිමුද?',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8D6E63),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: overallProgress,
                            minHeight: 10,
                            backgroundColor: Colors.white,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF4CAF50)), // Bright green progress
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'සම්පූර්ණ ප්‍රගතිය: $completedActivities/$totalActivities (${(overallProgress * 100).toInt()}%)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );

            // Grid View Builder
            // Uses a fixed cell height (mainAxisExtent) instead of an aspect
            // ratio. The card content has an (almost) fixed height, so deriving
            // the cell height from the width/orientation caused the bottom
            // overflow seen in portrait. A fixed extent keeps cards correct in
            // both orientations.
            Widget buildGridView(
                EdgeInsets padding, int crossAxisCount, double cellHeight) {
              return GridView.builder(
                padding: padding,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: cellHeight,
                ),
                itemCount: _modules.length,
                itemBuilder: (context, index) {
                  final module = _modules[index];
                  final theme = moduleThemes[module.id] ??
                      _ModuleTheme(
                          bgColor: Colors.white,
                          accentColor: const Color(0xFF0D8B6F));

                  return Card(
                    color: theme.bgColor,
                    elevation: 3,
                    shadowColor: theme.accentColor.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: BorderSide(
                        color: theme.accentColor
                            .withValues(alpha: 0.6), // Playful colored border
                        width: 3.5, // Thick kids-app style border
                      ),
                    ),
                    child: InkWell(
                      onTap: () => _onModuleTap(module),
                      borderRadius: BorderRadius.circular(28),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(
                                  module.icon,
                                  style: TextStyle(
                                    fontSize: 48,
                                    color: module.isLocked
                                        ? Colors.grey.withValues(alpha: 0.3)
                                        : null,
                                  ),
                                ),
                                if (module.isLocked)
                                  const Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Colors.red,
                                      child: Icon(Icons.lock_rounded,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              module.sinhalaTitle,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: theme.accentColor
                                    .darken(), // Slightly darker than accent
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (!module.isLocked) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: LinearProgressIndicator(
                                  value: module.progress,
                                  minHeight: 8,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.7),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      theme.accentColor),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(module.progress * 100).toInt()}% සම්පූර්ණයි',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: theme.accentColor.darken(0.15),
                                ),
                              ),
                            ] else
                              const Text(
                                'අගුළු හැරිය යුතුය',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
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
                  // Left Column: Progress Card
                  Container(
                    width: 340,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: SingleChildScrollView(
                      child: progressCard,
                    ),
                  ),
                  // Right Column: Grid
                  Expanded(
                    child: buildGridView(
                      const EdgeInsets.only(right: 16, top: 16, bottom: 16),
                      3,
                      200,
                    ),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  Container(
                    margin: const EdgeInsets.all(16),
                    child: progressCard,
                  ),
                  Expanded(
                    child: buildGridView(
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      2,
                      200,
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}

// Playful helpers to customize themes
class _ModuleTheme {
  final Color bgColor;
  final Color accentColor;
  _ModuleTheme({required this.bgColor, required this.accentColor});
}

extension _ColorDarken on Color {
  Color darken([double amount = 0.2]) {
    assert(amount >= 0 && amount <= 1);
    final hsv = HSVColor.fromColor(this);
    final darkenedValue = (hsv.value - amount).clamp(0.0, 1.0);
    return hsv.withValue(darkenedValue).toColor();
  }
}
