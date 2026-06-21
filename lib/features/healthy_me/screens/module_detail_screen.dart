import 'dart:ui' show ImageFilter;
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

  void _showLanguageSelectionDialog(BuildContext context, HealthActivity activity) {
    final themeColor = _themeColor;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Dialog(
            backgroundColor: Colors.white.withOpacity(0.92),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
              side: BorderSide(color: themeColor.withOpacity(0.4), width: 3),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isLandscape ? 12 : 24,
              ),
              constraints: BoxConstraints(maxWidth: isLandscape ? 500 : 420),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🗣️✨',
                      style: TextStyle(fontSize: isLandscape ? 32 : 44),
                    ),
                    SizedBox(height: isLandscape ? 8 : 16),
                    Text(
                      'භාෂාව තෝරන්න\nமொழி தேர்வு செய்யவும்\nSelect Language',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isLandscape ? 15 : 18,
                        fontWeight: FontWeight.bold,
                        color: themeColor.darken(0.15),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 12 : 24),
                    Row(
                      children: [
                        // Sinhala Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () {
                              Navigator.of(context).pop();
                              _navigateToActivity(context, activity, 'si');
                            },
                            emoji: '🇱🇰',
                            title: 'සිංහල',
                            titleColor: const Color(0xFF004D40),
                            gradientColors: const [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
                            borderColor: const Color(0xFF80CBC4),
                            compact: isLandscape,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Tamil Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () {
                              Navigator.of(context).pop();
                              _navigateToActivity(context, activity, 'ta');
                            },
                            emoji: '🦚',
                            title: 'தமிழ்',
                            titleColor: const Color(0xFFE65100),
                            gradientColors: const [Color(0xFFFFF3E0), Color(0xFFFFCC80)],
                            borderColor: const Color(0xFFFFB74D),
                            compact: isLandscape,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // English Option Card
                        Expanded(
                          child: _LanguageCard(
                            onTap: () {
                              Navigator.of(context).pop();
                              _navigateToActivity(context, activity, 'en');
                            },
                            emoji: '🇬🇧',
                            title: 'English',
                            titleColor: const Color(0xFF0D47A1),
                            gradientColors: const [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                            borderColor: const Color(0xFF90CAF9),
                            compact: isLandscape,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
    final themeColor = _themeColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.module.sinhalaTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [themeColor, themeColor.darken(0.15)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: themeColor.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        foregroundColor: Colors.white,
      ),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    MediaQuery.of(context).orientation == Orientation.landscape;

                // Frosted glass effect header card with glow border
                final headerCard = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor, themeColor.darken(0.18)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.25),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          widget.module.icon,
                          style: const TextStyle(fontSize: 64),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.module.sinhalaTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.module.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Styled Progress Bar Capsule
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            value: widget.module.progress,
                            minHeight: 14,
                            backgroundColor: Colors.black.withOpacity(0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ප්‍රගතිය: ${(widget.module.progress * 100).toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                );

                // Activities list
                Widget buildActivitiesList(EdgeInsets padding) {
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: padding,
                    itemCount: widget.module.activities.length,
                    itemBuilder: (context, index) {
                      final activity = widget.module.activities[index];

                      return _ActivityCard(
                        activity: activity,
                        themeColor: themeColor,
                        onTap: () {
                          _showLanguageSelectionDialog(context, activity);
                        },
                      );
                    },
                  );
                }

                Widget content;
                if (isLandscape) {
                  content = Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left Side: Header Card (Flexible constraint)
                      Expanded(
                        flex: 4,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          alignment: Alignment.center,
                          child: SingleChildScrollView(
                            child: headerCard,
                          ),
                        ),
                      ),
                      // Right Side: Activities List
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                    left: 20, right: 20, top: 24, bottom: 8),
                                child: Text(
                                  'ක්‍රියාකාරකම්',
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
                        ),
                      ),
                    ],
                  );
                } else {
                  content = SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(16),
                          child: headerCard,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                          child: Text(
                            'ක්‍රියාකාරකම්',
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
    );
  }
}

// ── Bouncy Language Selection Card ──────────────────────────────────────────
class _LanguageCard extends StatefulWidget {
  final VoidCallback onTap;
  final String emoji;
  final String title;
  final Color titleColor;
  final List<Color> gradientColors;
  final Color borderColor;
  final bool compact;

  const _LanguageCard({
    required this.onTap,
    required this.emoji,
    required this.title,
    required this.titleColor,
    required this.gradientColors,
    required this.borderColor,
    this.compact = false,
  });

  @override
  State<_LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends State<_LanguageCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.reverse(),
      onTapUp: (_) => _controller.forward(),
      onTapCancel: () => _controller.forward(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _controller,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: widget.compact ? 10 : 20,
            horizontal: 6,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(widget.compact ? 18 : 24),
            border: Border.all(
              color: widget.borderColor,
              width: widget.compact ? 2 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.borderColor.withOpacity(0.3),
                blurRadius: widget.compact ? 5 : 8,
                offset: Offset(0, widget.compact ? 2 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.emoji,
                style: TextStyle(fontSize: widget.compact ? 36 : 48),
              ),
              SizedBox(height: widget.compact ? 6 : 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.title,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: widget.compact ? 15 : 18,
                    fontWeight: FontWeight.bold,
                    color: widget.titleColor,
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

// ── ActivityCard Component ──────────────────────────────────────────────
class _ActivityCard extends StatefulWidget {
  final HealthActivity activity;
  final Color themeColor;
  final VoidCallback onTap;

  const _ActivityCard({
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
          margin: const EdgeInsets.only(bottom: 16),
          shadowColor: widget.themeColor.withOpacity(0.18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isCompleted ? Colors.green.shade200 : widget.themeColor.withOpacity(0.15),
              width: 2,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: isCompleted
                    ? [Colors.white, const Color(0xFFF1F8E9)]
                    : [Colors.white, Colors.white.withOpacity(0.95)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isCompleted
                            ? [const Color(0xFF81C784), const Color(0xFF4CAF50)]
                            : [widget.themeColor.withOpacity(0.2), widget.themeColor],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: (isCompleted ? Colors.green : widget.themeColor)
                              .withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.activity.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.activity.description,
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
                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                ],
              ),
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
