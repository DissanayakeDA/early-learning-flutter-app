import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'data/healthy_me_data.dart';
import 'models/health_module.dart';
import 'screens/module_detail_screen.dart';
import 'widgets/healthy_header_bar.dart';
import '../../core/localization/tr.dart';
import '../good_habits/screens/good_habits_library_screen.dart';
class HealthyMeQuestMapScreen extends StatefulWidget {
  const HealthyMeQuestMapScreen({super.key});

  @override
  State<HealthyMeQuestMapScreen> createState() =>
      _HealthyMeQuestMapScreenState();
}

class _HealthyMeQuestMapScreenState extends State<HealthyMeQuestMapScreen> with SingleTickerProviderStateMixin {
  late List<HealthModule> _modules;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _modules = healthyMeModules;
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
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

  String _getModuleTitle(BuildContext context, HealthModule module) {
    final langCode = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> localizations = {
      'handwashing_hero': {
        'si': 'අත් සේදීම',
        'ta': 'கை கழுவுதல்',
        'en': 'Handwashing Hero',
      },
      'bright_smile': {
        'si': 'දත් මදින්න',
        'ta': 'பல் துலக்குதல்',
        'en': 'Bright Smile',
      },
      'healthy_plate': {
        'si': 'සෞඛ්‍ය ආහාර',
        'ta': 'ஆரோக்கிய உணவு',
        'en': 'Healthy Plate',
      },
      'good_manners': {
        'si': 'හොඳ හැසිරීම්',
        'ta': 'நற்பண்புகள்',
        'en': 'Good Manners',
      },
      'safe_home': {
        'si': 'ආරක්ෂිත ගෙදර',
        'ta': 'பாதுகாப்பான இல்லம்',
        'en': 'Safe Home',
      },
      'medicine_safety': {
        'si': 'බෙහෙත් ආරක්ෂාව',
        'ta': 'மருந்து பாதுகாப்பு',
        'en': 'Medicine Safety',
      },
      'electricity_safety': {
        'si': 'විදුලි ආරක්ෂාව',
        'ta': 'மின்சார பாதுகாப்பு',
        'en': 'Electricity Safety',
      },
      'trusted_adult': {
        'si': 'විශ්වාසවන්තයින්',
        'ta': 'நம்பகமான பெரியவர்கள்',
        'en': 'Trusted Adult',
      },
      'body_safety': {
        'si': 'ශරීර ආරක්ෂාව',
        'ta': 'உடல் பாதுகாப்பு',
        'en': 'Body Safety',
      },
      'mosquito_detective': {
        'si': 'මදුරු මාරකයා',
        'ta': 'கொசு ஒழிப்பு',
        'en': 'Mosquito Detective',
      },
      'road_safety': {
        'si': 'පාරේ ආරක්ෂාව',
        'ta': 'சாலை பாதுகாப்பு',
        'en': 'Road Safety',
      },
      'fire_safety': {
        'si': 'ගින්නෙන් ආරක්ෂාව',
        'ta': 'தீ பாதுகாப்பு',
        'en': 'Fire Safety',
      },
      'active_body': {
        'si': 'ක්‍රියාශීලී දිවිය',
        'ta': 'சுறுசுறுப்பான உடல்',
        'en': 'Active Body',
      },
      'good_sleep': {
        'si': 'සුව නින්ද',
        'ta': 'நல்ல தூக்கம்',
        'en': 'Good Sleep',
      },
      'hydration_hero': {
        'si': 'නීරෝගී පැන්',
        'ta': 'ஆரோக்கியமான நீர் அருந்துதல்',
        'en': 'Hydration Hero',
      },
      'animal_safety': {
        'si': 'සත්ව ආරක්ෂාව',
        'ta': 'விலங்கு பாதுகாப்பு',
        'en': 'Animal Safety',
      },
      'eye_care': {
        'si': 'නෙත් සුරකිමු',
        'ta': 'கண் பாதுகாப்பு',
        'en': 'Eye Care',
      },
      'nail_care': {
        'si': 'පිරිසිදු නියපොතු',
        'ta': 'நகப் பராமரிப்பு',
        'en': 'Nail Care',
      },
      'ear_care': {
        'si': 'කන් සුරකිමු',
        'ta': 'காது பாதுகாப்பு',
        'en': 'Ear Care',
      },
      'clean_surroundings': {
        'si': 'පිරිසිදු වටපිටාව',
        'ta': 'சுத்தமான சுற்றுப்புறம்',
        'en': 'Clean Surroundings',
      },
      'sneeze_safe': {
        'si': 'කිවිසුම් සහ කැස්ස',
        'ta': 'தும்மல் மற்றும் இருமல் பாதுகாப்பு',
        'en': 'Sneeze Safe',
      },
      'clean_belongings': {
        'si': 'බඩුමුට්ටු පරිස්සම් කරමු',
        'ta': 'பொருட்களைப் பாதுகாத்தல்',
        'en': 'Clean Belongings',
      },
      'clean_room': {
        'si': 'පිරිසිදු කාමරය',
        'ta': 'சுத்தமான அறை',
        'en': 'Clean Room',
      },
      'garbage_disposal': {
        'si': 'කසළ බඳුනට දමමු',
        'ta': 'குப்பைகளை அகற்றுதல்',
        'en': 'Garbage Disposal',
      },
    };

    final mapped = localizations[module.id];
    if (mapped != null) {
      return mapped[langCode] ?? mapped['si'] ?? module.sinhalaTitle;
    }

    if (langCode == 'en') return module.title;
    return module.sinhalaTitle.isNotEmpty ? module.sinhalaTitle : module.title;
  }

  void _showParentGate(HealthModule module) {
    const num1 = 12;
    const num2 = 8;
    const correctAnswer = num1 + num2;
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Row(
            children: [
              const Text('🔒', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(context, 'මව්පියන් සඳහා පමණයි', ta: 'பெற்றோருக்கு மட்டும்', en: 'For Parents Only'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF5D4037)),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr(context, 'මෙම කොටස විවෘත කිරීමට පහත ගණිත ගැටලුව විසඳන්න:', ta: 'இந்தப் பகுதியைத் திறக்க கீழே உள்ள கணிதப் புதிரைத் தீர்க்கவும்:', en: 'Solve the math problem below to unlock this section:'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC8E6C9), width: 2),
                ),
                child: const Text(
                  '$num1 + $num2 = ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2E7D32)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: tr(context, 'පිළිතුර මෙතන ලියන්න', ta: 'பதிலை இங்கே எழுதவும்', en: 'Write the answer here'),
                  hintStyle: const TextStyle(fontSize: 14),
                  fillColor: const Color(0xFFF5F5F5),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                tr(context, 'අවලංගု කරන්න', ta: 'ரத்துசெய்', en: 'Cancel'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final ans = int.tryParse(textController.text);
                if (ans == correctAnswer) {
                  Navigator.of(context).pop();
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
                  final moduleTitle = _getModuleTitle(context, module);
                  final successMsg = tr(
                    context,
                    '$moduleTitle කොටස සාර්ථකව විවෘත විය!',
                    ta: '$moduleTitle பகுதி வெற்றிகரமாக திறக்கப்பட்டது!',
                    en: '$moduleTitle section successfully unlocked!',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(successMsg)),
                  );
                  _navigateToModule(
                      _modules.firstWhere((m) => m.id == module.id));
                } else {
                  final errorMsg = tr(
                    context,
                    'වැරදි පිළිතුරකි! නැවත උත්සාහ කරන්න.',
                    ta: 'தவறான பதில்! மீண்டும் முயற்சிக்கவும்.',
                    en: 'Incorrect answer! Try again.',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(errorMsg)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D8B6F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                tr(context, 'තහවුරු කරන්න', ta: 'உறுதிப்படுத்து', en: 'Confirm'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalActivities = 0;
    int completedActivities = 0;
    for (var m in _modules) {
      totalActivities += m.activities.length;
      completedActivities += m.activities.where((a) => a.isCompleted).length;
    }
    final overallProgress =
        totalActivities > 0 ? completedActivities / totalActivities : 0.0;

    final Map<String, _ModuleTheme> moduleThemes = {
      'handwashing_hero': _ModuleTheme(
          bgColor: const Color(0xFFE3F2FD),
          accentColor: const Color(0xFF1E88E5)),
      'bright_smile': _ModuleTheme(
          bgColor: const Color(0xFFFFFDF0),
          accentColor: const Color(0xFFFFD54F)),
      'healthy_plate': _ModuleTheme(
          bgColor: const Color(0xFFE8F5E9),
          accentColor: const Color(0xFF43A047)),
      'good_manners': _ModuleTheme(
          bgColor: const Color(0xFFF3E5F5),
          accentColor: const Color(0xFF8E24AA)),
      'safe_home': _ModuleTheme(
          bgColor: const Color(0xFFFFF3E0),
          accentColor: const Color(0xFFFB8C00)),
      'medicine_safety': _ModuleTheme(
          bgColor: const Color(0xFFFFEBEE),
          accentColor: const Color(0xFFE53935)),
      'electricity_safety': _ModuleTheme(
          bgColor: const Color(0xFFE0F7FA),
          accentColor: const Color(0xFF00ACC1)),
      'trusted_adult': _ModuleTheme(
          bgColor: const Color(0xFFE0F2F1),
          accentColor: const Color(0xFF00897B)),
      'body_safety': _ModuleTheme(
          bgColor: const Color(0xFFF3E5F5),
          accentColor: const Color(0xFF5E35B1)),
      'mosquito_detective': _ModuleTheme(
          bgColor: const Color(0xFFF1F8E9),
          accentColor: const Color(0xFF7CB342)),
      'road_safety': _ModuleTheme(
          bgColor: const Color(0xFFECEFF1),
          accentColor: const Color(0xFF607D8B)),
      'fire_safety': _ModuleTheme(
          bgColor: const Color(0xFFFFF3E0),
          accentColor: const Color(0xFFE65100)),
      'active_body': _ModuleTheme(
          bgColor: const Color(0xFFF1F8E9),
          accentColor: const Color(0xFF558B2F)),
      'good_sleep': _ModuleTheme(
          bgColor: const Color(0xFFE8EAF6),
          accentColor: const Color(0xFF3F51B5)),
      'hydration_hero': _ModuleTheme(
          bgColor: const Color(0xFFE0F7FA),
          accentColor: const Color(0xFF00ACC1)),
      'animal_safety': _ModuleTheme(
          bgColor: const Color(0xFFEFEBE9),
          accentColor: const Color(0xFF6D4C41)),
      'eye_care': _ModuleTheme(
          bgColor: const Color(0xFFF9F0DA),
          accentColor: const Color(0xFFD48F1F)),
      'nail_care': _ModuleTheme(
          bgColor: const Color(0xFFFCE4EC),
          accentColor: const Color(0xFFD81B60)),
      'ear_care': _ModuleTheme(
          bgColor: const Color(0xFFFFFDF0),
          accentColor: const Color(0xFFFFD54F)),
      'clean_surroundings': _ModuleTheme(
          bgColor: const Color(0xFFE8F5E9),
          accentColor: const Color(0xFF2E7D32)),
      'sneeze_safe': _ModuleTheme(
          bgColor: const Color(0xFFE0F7FA),
          accentColor: const Color(0xFF00ACC1)),
      'clean_belongings': _ModuleTheme(
          bgColor: const Color(0xFFFFF3E0),
          accentColor: const Color(0xFFFB8C00)),
      'clean_room': _ModuleTheme(
          bgColor: const Color(0xFFF3E5F5),
          accentColor: const Color(0xFF8E24AA)),
      'garbage_disposal': _ModuleTheme(
          bgColor: const Color(0xFFFFEBEE),
          accentColor: const Color(0xFFE53935)),
    };

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Image.asset(
              'assets/images/background/main_bg.jpg',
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
                      backgroundColor: Colors.white.withOpacity(0.5),
                      child: const BackButton(),
                    ),
                  ),
                ),
                const _GoodHabitsBanner(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                final isLandscape =
                    MediaQuery.of(context).orientation == Orientation.landscape;

                final progressCard = _HealthyBunnyBanner(
                  completed: completedActivities,
                  total: totalActivities,
                  floatAnim: _floatController,
                );

                // Grid View Builder (Responsive Dynamic columns count)
                Widget buildGridView(
                    EdgeInsets padding, int defaultCrossAxisCount, double cellHeight) {
                  final width = MediaQuery.of(context).size.width;
                  int crossAxisCount = defaultCrossAxisCount;
                  if (width > 900) {
                    crossAxisCount = isLandscape ? 4 : 3;
                  } else if (width > 600) {
                    crossAxisCount = isLandscape ? 3 : 2;
                  }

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
                        shadowColor: theme.accentColor.withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                          side: BorderSide(
                            color: theme.accentColor.withOpacity(0.6),
                            width: 3.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              InkWell(
                                onTap: () => _onModuleTap(module),
                                borderRadius: BorderRadius.circular(24),
                                child: SizedBox.expand(
                                  child: Image.asset(
                                    'assets/icons/healthy_me/${module.id}.png',
                                    fit: BoxFit.cover,
                                    // Make it slightly transparent if locked
                                    color: module.isLocked ? Colors.white.withValues(alpha: 0.3) : null,
                                    colorBlendMode: module.isLocked ? BlendMode.modulate : null,
                                  ),
                                ),
                              ),
                              // Frosted lock overlay
                              if (module.isLocked)
                                Positioned.fill(
                                  child: GestureDetector(
                                    onTap: () => _onModuleTap(module),
                                    child: ClipRRect(
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
                                        child: Container(
                                          color: Colors.black.withOpacity(0.08),
                                          alignment: Alignment.center,
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.9),
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.15),
                                                  blurRadius: 8,
                                                )
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.lock_rounded,
                                              color: Color(0xFFD32F2F),
                                              size: 28,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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
        ],
      ),
    ),
        ],
      ),
    );
  }
}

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

// ── BubblePainter ───────────────────────────────────────────────────────────
class BubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB2DFDB).withOpacity(0.2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.3), 35, paint);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.2), 50, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.65), 25, paint);
    canvas.drawCircle(Offset(size.width * 0.25, size.height * 0.8), 45, paint);
    canvas.drawCircle(Offset(size.width * 0.05, size.height * 0.6), 18, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Good habits banner -----------------------------------------------------

class _GoodHabitsBanner extends StatelessWidget {
  const _GoodHabitsBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const GoodHabitsLibraryScreen(),
              transitionsBuilder: (_, anim, __, child) {
                return FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                    ),
                    child: child,
                  ),
                );
              },
              transitionDuration: const Duration(milliseconds: 380),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFCC80), Color(0xFFFF8F00)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8F00).withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🌟', style: TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(context, 'හොඳ පුරුදු වීඩියෝ', ta: 'நல்ல பழக்க வீடியோ', en: 'Good habits videos'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(context, 'කුඩා වීඩියෝ බලලා හොඳ පුරුදු ඉගෙන ගමු', ta: 'சிறிய வீடியோக்களைப் பார்த்து நல்ல பழக்கங்களைக் கற்றுக்கொள்வோம்', en: 'Watch short videos and learn good habits'),
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFFFF8F00),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Healthy Bunny Banner ───────────────────────────────────────────────────────

class _HealthyBunnyBanner extends StatelessWidget {
  const _HealthyBunnyBanner({
    required this.completed,
    required this.total,
    required this.floatAnim,
  });

  final int completed;
  final int total;
  final Animation<double> floatAnim;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF56C170), Color(0xFF1B7F5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B7F5A).withValues(alpha: 0.38),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: CustomPaint(painter: _BannerDotsPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: floatAnim,
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, -6 * floatAnim.value),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image.asset(
                          'assets/images/bunny_happy_face.png',
                          width: 68,
                          height: 68,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Text(
                            '🐰',
                            style: TextStyle(fontSize: 54),
                          ),
                        ),
                        const Positioned(
                          right: -6,
                          bottom: -4,
                          child: Text('🔎', style: TextStyle(fontSize: 20)),
                        ),
                        const Positioned(
                          left: -6,
                          top: -4,
                          child: Text('✨', style: TextStyle(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr(
                          context,
                          'අපි සෙල්ලම් කරමින් නීරෝගීව ඉඳිමු!',
                          ta: 'விளையாடிக்கொண்டே ஆரோக்கியமாக இருப்போம்!',
                          en: "Let's stay healthy while playing!",
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.28),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          context,
                          'සම්පූර්ණ ප්‍රගතිය: $completed / $total  ⭐',
                          ta: 'ஒட்டுமொத்த முன்னேற்றம்: $completed / $total  ⭐',
                          en: 'Overall Progress: $completed / $total  ⭐',
                        ),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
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

class _BannerDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    final rand = math.Random(42);
    for (int i = 0; i < 18; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = 6.0 + rand.nextDouble() * 18;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

