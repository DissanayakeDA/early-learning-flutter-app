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
              const Expanded(
                child: Text(
                  'මව්පියන් සඳහා පමණයි',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF5D4037)),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'මෙම කොටස විවෘත කිරීමට පහත ගණිත ගැටලුව විසඳන්න:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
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
                  hintText: 'පිළිතුර මෙතන ලියන්න',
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
              child: const Text('අවලංගු කරන්න', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('තහවුරු කරන්න', style: TextStyle(fontWeight: FontWeight.bold)),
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
    };

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFDF3), // Warm cream
                    Color(0xFFE0F2F1), // Soft mint green
                  ],
                ),
              ),
            ),
          ),
          // Bubbles background decoration
          Positioned.fill(
            child: CustomPaint(
              painter: BubblePainter(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const HealthyHeaderBar(
                  title: 'සුවෙන් සිටිමු',
                  themeColor: Color(0xFF0D8B6F),
                ),
                const _GoodHabitsBanner(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                final isLandscape =
                    MediaQuery.of(context).orientation == Orientation.landscape;

                // Glassmorphic Progress Card
                final progressCard = ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                            color: const Color(0xFFFFD54F).withOpacity(0.5),
                            width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD54F).withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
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
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF5D4037),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'අපි සෙල්ලම් කරමින් නීරෝගීව හා ආරක්ෂිතව ඉන්න හැටි ඉගෙන ගනිමුද?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF7D5A50),
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  decoration: BoxDecoration(
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.green.withOpacity(0.2),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: overallProgress,
                                      minHeight: 10,
                                      backgroundColor: Colors.white.withOpacity(0.5),
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF4CAF50)),
                                    ),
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
                    ),
                  ),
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
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        module.icon,
                                        style: TextStyle(
                                          fontSize: module.sinhalaTitle.isEmpty ? 76 : 48,
                                          color: module.isLocked
                                              ? Colors.grey.withOpacity(0.2)
                                              : null,
                                        ),
                                      ),
                                      if (module.sinhalaTitle.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          module.sinhalaTitle,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: theme.accentColor.darken(),
                                          ),
                                        ),
                                      ],
                                      if (module.sinhalaTitle.isNotEmpty && !module.isLocked) ...[
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(5),
                                          child: LinearProgressIndicator(
                                            value: module.progress,
                                            minHeight: 8,
                                            backgroundColor:
                                                Colors.white.withOpacity(0.7),
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                                theme.accentColor),
                                          ),
                                        ),
                                      ] else if (module.isLocked) ...[
                                        const SizedBox(height: 12),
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
                                    ],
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
                  child: Text('??', style: TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(context, '??? ?????? ??????', ta: '???? ????? ??????', en: 'Good habits videos'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr(context, '???? ?????? ???? ??? ?????? ???? ???', ta: '????? ????????????? ???????? ???? ???????????? ???????????????', en: 'Watch short videos and learn good habits'),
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

