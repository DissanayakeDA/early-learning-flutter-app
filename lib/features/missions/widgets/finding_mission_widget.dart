import 'package:flutter/material.dart';
import 'feedback_popup.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/models/mission_model.dart';
import '../screens/mission_screen.dart';
import 'mission_instruction_card.dart';
import 'theme_environment_wrapper.dart';

class HiddenItem {
  final String id;
  final IconData? icon;
  final String? imagePath;
  final String? emoji;
  final String name;
  final Offset position;
  bool isFound;

  HiddenItem({
    required this.id,
    this.icon,
    this.imagePath,
    this.emoji,
    required this.name,
    required this.position,
    this.isFound = false,
  });
}

class FindingMissionWidget extends StatefulWidget {
  final MissionModel mission;
  final Function(double) onProgress;
  final Function(String)? playFairyAudio;

  const FindingMissionWidget({super.key, required this.mission, required this.onProgress, this.playFairyAudio});

  @override
  State<FindingMissionWidget> createState() => _FindingMissionWidgetState();
}

class _FindingMissionWidgetState extends State<FindingMissionWidget> {
  late List<HiddenItem> _items;
  late String _backgroundImage;
  double _globeTurns = 0.0;
  bool _isGlobeSpinning = false;
  bool _isBoatFloating = false;
  bool _isCraneFlying = false;
  bool _isMoneySparkling = false;
  bool _isScaleWobbling = false;
  final AudioPlayer _sfxPlayer = AudioPlayer();

  @override
  void dispose() {
    _sfxPlayer.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.mission.themeId == 'THEME_SCHOOL') {
      _backgroundImage = 'assets/images/finding_classroom.png';
      _items = [
        HiddenItem(id: 'pen', icon: Icons.edit_rounded, name: 'පෑන', position: const Offset(0.3, 0.5)),
        HiddenItem(id: 'bag', icon: Icons.backpack_rounded, name: 'බෑගය', position: const Offset(0.7, 0.8)),
        HiddenItem(id: 'bottle', icon: Icons.local_drink_rounded, name: 'බෝතලය', position: const Offset(0.5, 0.7)),
        HiddenItem(id: 'pencilcase', icon: Icons.cases_rounded, name: 'පැන්සල් පෙට්ටිය', position: const Offset(0.2, 0.2)),
        HiddenItem(id: 'globe', icon: Icons.public_rounded, name: 'ගෝලය', position: const Offset(0.6, 0.4)),
        HiddenItem(id: 'lamp', icon: Icons.light_rounded, name: 'ලාම්පුව', position: const Offset(0.8, 0.6)),
      ];
    } else if (widget.mission.themeId == 'THEME_VILLAGE') {
      _backgroundImage = 'assets/images/village_hidden_objects_bg.png';
      _items = [
        HiddenItem(id: 'boat', emoji: '⛵', name: 'බෝට්ටුව', position: const Offset(0.88, 0.88)), // Moved to bottom right corner
        HiddenItem(id: 'bridge', emoji: '🌉', name: 'පාලම', position: const Offset(0.15, 0.72)),
        HiddenItem(id: 'jackfruit', emoji: '🍈', name: 'කොස්', position: const Offset(0.28, 0.85)),
        HiddenItem(id: 'crane', emoji: '🦢', name: 'කොකා', position: const Offset(0.72, 0.82)),
        HiddenItem(id: 'duck', emoji: '🦆', name: 'තාරාවා', position: const Offset(0.80, 0.40)),
        HiddenItem(id: 'bucket', emoji: '🪣', name: 'බාල්දිය', position: const Offset(0.50, 0.70)),
      ];
    } else if (widget.mission.themeId == 'THEME_MARKET') {
      _backgroundImage = 'assets/images/market_finding_bg.png';
      _items = [
        HiddenItem(id: 'fish', icon: Icons.set_meal_rounded, name: 'මාළු', position: const Offset(0.18, 0.80)),
        HiddenItem(id: 'scale', icon: Icons.scale_rounded, name: 'තරාදිය', position: const Offset(0.50, 0.35)),
        HiddenItem(id: 'money', icon: Icons.monetization_on_rounded, name: 'සල්ලි', position: const Offset(0.80, 0.52)),
        HiddenItem(id: 'papaya', icon: Icons.eco_rounded, name: 'පැපොල්', position: const Offset(0.85, 0.80)),
        HiddenItem(id: 'greens', icon: Icons.grass_rounded, name: 'පළා මිටිය', position: const Offset(0.40, 0.60)),
      ];
    } else {
      _backgroundImage = 'assets/images/cluttered_room_pink.png';
      _items = [
        HiddenItem(id: 'rabbit', imagePath: 'assets/images/home_find_rabbit.png', name: 'හාවා', position: const Offset(0.8, 0.1)),
        HiddenItem(id: 'car', imagePath: 'assets/images/home_find_blue_car.png', name: 'නිල් කාරය', position: const Offset(0.25, 0.75)),
        HiddenItem(id: 'calendar', imagePath: 'assets/images/home_find_calendar.png', name: 'දින දර්ශනය', position: const Offset(0.1, 0.4)),
        HiddenItem(id: 'books', imagePath: 'assets/images/home_find_books.png', name: 'පොත්', position: const Offset(0.8, 0.3)),
        HiddenItem(id: 'pen', imagePath: 'assets/images/home_find_pen.png', name: 'පෑන', position: const Offset(0.5, 0.6)),
      ];
    }
  }

  String get _instructionText {
    switch (widget.mission.themeId) {
      case 'THEME_SCHOOL':
        return 'පන්ති කාමරේ හංගිලා ඇති දේ හොයමු 🏫\nහංගිලා තියෙන දේ ස්පර්ශ කරන්න!';
      case 'THEME_VILLAGE':
        return 'ගමේ හංගිලා ඇති දේ හොයමු 🌳\nහංගිලා තියෙන දේ ස්පර්ශ කරන්න!';
      case 'THEME_MARKET':
        return 'ගොවිපොළේ හංගිලා ඇති දේ හොයමු 🏪\nහංගිලා තියෙන දේ ස්පර්ශ කරන්න!';
      default:
        return 'කාමරේ හංගිලා ඇති දේ හොයමු 🏠\nහංගිලා තියෙන දේ ස්පර්ශ කරන්න!';
    }
  }

  String get _audioPromptPath {
    if (widget.mission.themeId == 'THEME_HOME' || 
        (widget.mission.themeId != 'THEME_SCHOOL' && 
         widget.mission.themeId != 'THEME_VILLAGE' && 
         widget.mission.themeId != 'THEME_MARKET')) {
      return 'audio/fairy_find_home_start.mp3';
    }
    return 'audio/fairy_finding_mission.mp3';
  }

  void _handleTap(int index) {
    final item = _items[index];
    if (item.isFound) return;

    if (widget.mission.themeId == 'THEME_SCHOOL' && item.id == 'globe') {
      setState(() {
        _isGlobeSpinning = true;
        _globeTurns += 4.0; // 4 full 360-degree rotations
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _isGlobeSpinning = false;
          _items[index].isFound = true;
        });
        _completeFound(index);
      });
    } else if (widget.mission.themeId == 'THEME_VILLAGE' && item.id == 'boat') {
      setState(() {
        _isBoatFloating = true;
      });
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (!mounted) return;
        setState(() {
          _isBoatFloating = false;
          _items[index].isFound = true;
        });
        _completeFound(index);
      });
    } else if (widget.mission.themeId == 'THEME_VILLAGE' && item.id == 'crane') {
      setState(() {
        _isCraneFlying = true;
      });
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (!mounted) return;
        setState(() {
          _isCraneFlying = false;
          _items[index].isFound = true;
        });
        _completeFound(index);
      });
    } else if (widget.mission.themeId == 'THEME_MARKET' && item.id == 'money') {
      setState(() {
        _isMoneySparkling = true;
      });
      _sfxPlayer.play(AssetSource('audio/coin_clink.wav'));
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (!mounted) return;
        setState(() {
          _isMoneySparkling = false;
          _items[index].isFound = true;
        });
        _completeFound(index);
      });
    } else if (widget.mission.themeId == 'THEME_MARKET' && item.id == 'scale') {
      setState(() {
        _isScaleWobbling = true;
      });
      _sfxPlayer.play(AssetSource('audio/tap.mp3'));
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (!mounted) return;
        setState(() {
          _isScaleWobbling = false;
          _items[index].isFound = true;
        });
        _completeFound(index);
      });
    } else {
      _sfxPlayer.play(AssetSource('audio/tap.mp3'));
      setState(() {
        _items[index].isFound = true;
      });
      _completeFound(index);
    }
  }

  void _completeFound(int index) {
    int foundCount = _items.where((item) => item.isFound).length;
    widget.onProgress(foundCount / _items.length);

    if (foundCount >= _items.length) {
      final isHome = widget.mission.themeId != 'THEME_SCHOOL' && widget.mission.themeId != 'THEME_VILLAGE' && widget.mission.themeId != 'THEME_MARKET';
      if (isHome) {
        widget.playFairyAudio?.call('audio/fairy_find_home_end.mp3');
      }
      
      Future.delayed(Duration(milliseconds: isHome ? 6000 : 1000), () {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => FeedbackPopup(
            isSuccess: true,
            onAction: () {
              final nextMission = MissionModel()
                ..missionId = 'M_DEMO_004'
                ..themeId = widget.mission.themeId
                ..activityType = 'drawing_game';
                
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => MissionScreen(mission: nextMission)),
              );
            },
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSchool = widget.mission.themeId == 'THEME_SCHOOL';
    final isVillage = widget.mission.themeId == 'THEME_VILLAGE';
    final isMarket = widget.mission.themeId == 'THEME_MARKET';
    return ThemeEnvironmentWrapper(
      themeId: widget.mission.themeId,
      child: Stack(
        children: [
          // Gradient overlay at top for readability
          Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          if (isSchool)
            const Positioned(
              right: 30,
              top: 50,
              child: ClassroomWindowWithParallax(),
            ),
          if (isMarket)
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: MarketRoofAndGarlandOverlay(),
            ),
          // Instruction card overlay at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MissionInstructionCard(
              themeId: widget.mission.themeId,
              text: _instructionText,
              onPlayAudio: () => _sfxPlayer.play(AssetSource(_audioPromptPath)),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: _items.asMap().entries.map((entry) {
                  int index = entry.key;
                  HiddenItem item = entry.value;
                  // Make village icons smaller
                  final double size = isVillage ? 72.0 : 86.0;
                  final double offset = size / 2;
                  
                  Widget itemWidget = Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSchool
                          ? const Color(0xFF0D47A1).withValues(alpha: 0.82) // Deep chalkboard blue sticker back
                          : ((isSchool || isMarket) 
                              ? Colors.black.withValues(alpha: 0.6) 
                              : (!isVillage 
                                  ? Colors.amber.shade50.withValues(alpha: 0.92) // Cozy warm background for Home
                                  : Colors.white.withValues(alpha: 0.9))),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: isSchool 
                              ? Colors.cyanAccent.withValues(alpha: 0.9) // Glowing cyan sticker outline
                              : (isMarket 
                                  ? Colors.orangeAccent.withValues(alpha: 0.8) 
                                  : (!isVillage 
                                      ? const Color(0xFFFFB74D).withValues(alpha: 0.75) // Golden glow
                                      : Colors.pinkAccent.withValues(alpha: 0.8))),
                          blurRadius: 15,
                          spreadRadius: 2,
                        )
                      ],
                      border: Border.all(
                          color: isSchool 
                              ? Colors.cyanAccent 
                              : (isMarket 
                                  ? Colors.orangeAccent 
                                  : (!isVillage 
                                      ? const Color(0xFF8D6E63) // Wooden frame
                                      : Colors.pinkAccent)), 
                          width: isSchool ? 3.5 : (!isSchool && !isMarket && !isVillage ? 3.0 : 2.0)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (item.imagePath != null)
                          ClipOval(
                            child: Image.asset(item.imagePath!, width: isVillage ? 35 : 50, height: isVillage ? 35 : 50, fit: BoxFit.cover),
                          )
                        else if (item.emoji != null)
                          Text(
                            item.emoji!,
                            style: TextStyle(fontSize: isVillage ? 28 : 32),
                          )
                        else if (item.icon != null)
                          Icon(
                            item.icon,
                            color: isSchool 
                                ? Colors.cyanAccent 
                                : (isMarket 
                                    ? Colors.orangeAccent 
                                    : (!isVillage 
                                        ? const Color(0xFF8D6E63) 
                                        : Colors.pink)),
                            size: isVillage ? 24 : 30,
                          ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            item.name,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: (isSchool || isMarket) 
                                  ? Colors.white 
                                  : (!isVillage 
                                      ? const Color(0xFF5D4037) // Cozy brown text
                                      : Colors.black),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (isVillage && item.id == 'boat') {
                    itemWidget = TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _isBoatFloating ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 2000),
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(value * 110.0, sin(value * pi * 4.0) * 8.0),
                          child: Transform.rotate(
                            angle: sin(value * pi * 4.0) * 0.08, // gentle rocking
                            child: child,
                          ),
                        );
                      },
                      child: itemWidget,
                    );
                  } else if (isVillage && item.id == 'crane') {
                    itemWidget = TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _isCraneFlying ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 2000),
                      builder: (context, value, child) {
                        final bool flap = (value * 20).toInt() % 2 == 0;
                        final String currentEmoji = _isCraneFlying ? (flap ? '🦢' : '🕊️') : '🦢';
                        final double angle = sin(value * pi * 8.0) * 0.2;
                        return Transform.translate(
                          offset: Offset(value * 80.0, -value * 140.0),
                          child: Transform.rotate(
                            angle: angle,
                            child: Transform.scale(
                              scale: 1.0 + value * 0.2,
                              child: Container(
                                width: size,
                                height: size,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.pinkAccent.withValues(alpha: 0.8),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    )
                                  ],
                                  border: Border.all(color: Colors.pinkAccent, width: 2.0),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      currentEmoji,
                                      style: TextStyle(fontSize: isVillage ? 28 : 32),
                                    ),
                                    const SizedBox(height: 2),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                      child: Text(
                                        item.name,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  } else if (isMarket && item.id == 'money') {
                    itemWidget = TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _isMoneySparkling ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 2000),
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            child!,
                            if (_isMoneySparkling)
                              CoinSparkleWidget(progress: value),
                          ],
                        );
                      },
                      child: itemWidget,
                    );
                  } else if (isMarket && item.id == 'scale') {
                    itemWidget = TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _isScaleWobbling ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 2000),
                      builder: (context, value, child) {
                        final angle = sin(value * pi * 8.0) * 0.18; // rapid rocking
                        return Transform.rotate(
                          angle: angle,
                          child: child,
                        );
                      },
                      child: itemWidget,
                    );
                  }

                  return Positioned(
                    left: item.position.dx * constraints.maxWidth - offset,
                    top: item.position.dy * constraints.maxHeight - offset,
                    child: GestureDetector(
                      onTap: () => _handleTap(index),
                      child: AnimatedOpacity(
                        opacity: (isSchool && _isGlobeSpinning && item.id == 'globe') 
                            ? 1.0 
                            : (item.isFound ? 0.0 : 1.0),
                        duration: const Duration(milliseconds: 550),
                        child: AnimatedScale(
                          scale: (isSchool && _isGlobeSpinning && item.id == 'globe') 
                              ? 1.3 
                              : (item.isFound ? 2.0 : 1.0),
                          duration: const Duration(milliseconds: 550),
                          child: AnimatedRotation(
                            turns: (isSchool && item.id == 'globe') 
                                ? _globeTurns 
                                : ((isSchool && item.isFound) ? 1.0 : 0.0),
                            duration: (isSchool && item.id == 'globe') 
                                ? const Duration(milliseconds: 1500) 
                                : const Duration(milliseconds: 600),
                            curve: (isSchool && item.id == 'globe') 
                                ? Curves.easeInOutCubic 
                                : Curves.easeOutBack,
                            child: itemWidget,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }
          ),
          
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: isSchool
                      ? const Color(0xFF263238).withValues(alpha: 0.92) // Blackboard slate plaque
                      : ((isSchool || isVillage || isMarket) 
                          ? const Color(0xFF1A237E).withValues(alpha: 0.85) 
                          : const Color(0xFF8D6E63).withValues(alpha: 0.92)), // Wooden board counter for Home
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isSchool
                          ? const Color(0xFF8D6E63) // Slate wooden frame border
                          : ((isSchool || isVillage || isMarket) 
                              ? Colors.cyanAccent.shade400 
                              : const Color(0xFFFFD54F)), // Gold frame border
                      width: 2.5),
                  boxShadow: [
                    BoxShadow(
                        color: isSchool
                            ? Colors.black38
                            : ((isSchool || isVillage || isMarket) 
                                ? Colors.cyanAccent.withValues(alpha: 0.5) 
                                : Colors.black38), 
                        blurRadius: 10, 
                        spreadRadius: 2, 
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Text(
                  '${_items.where((i) => i.isFound).length} / ${_items.length}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isSchool 
                        ? Colors.white // Chalk white text
                        : ((isSchool || isVillage || isMarket) 
                            ? Colors.cyanAccent 
                            : const Color(0xFFFFD54F)), // Gold text
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// School theme custom classroom window with parallax clouds/birds

class ClassroomWindowWithParallax extends StatefulWidget {
  const ClassroomWindowWithParallax({super.key});

  @override
  State<ClassroomWindowWithParallax> createState() => _ClassroomWindowWithParallaxState();
}

class _ClassroomWindowWithParallaxState extends State<ClassroomWindowWithParallax> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.lightBlue.shade100,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Sky gradient background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [Colors.blue.shade300, Colors.lightBlue.shade100],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          
          // Parallax Clouds and Birds
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final double value = _controller.value;
              
              // Cloud 1 position (slower)
              final double cloud1X = 150 - (value * 230) % 230;
              // Cloud 2 position (faster, different height)
              final double cloud2X = 170 - (value * 310) % 230;
              // Bird position (rapid flapping + movement)
              final double birdX = -30 + (value * 280) % 230;
              final double birdY = 15 + sin(value * pi * 8) * 12;
              final bool isBirdFlapping = (value * 40).toInt() % 2 == 0;

              return Stack(
                children: [
                  // Cloud 1
                  Positioned(
                    left: cloud1X,
                    top: 10,
                    child: const Opacity(
                      opacity: 0.85,
                      child: Icon(Icons.cloud_rounded, color: Colors.white, size: 32),
                    ),
                  ),
                  // Cloud 2
                  Positioned(
                    left: cloud2X,
                    top: 35,
                    child: Opacity(
                      opacity: 0.7,
                      child: Icon(Icons.cloud_rounded, color: Colors.white.withValues(alpha: 0.9), size: 22),
                    ),
                  ),
                  // Bird
                  Positioned(
                    left: birdX,
                    top: birdY,
                    child: Text(
                      isBirdFlapping ? '🕊️' : '🐦',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              );
            },
          ),
          
          // Window Panes Grid (Window Frame overlay)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.brown.shade700,
                  width: 6,
                ),
              ),
              child: Stack(
                children: [
                  // Vertical bar
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 4,
                      color: Colors.brown.shade700,
                    ),
                  ),
                  // Horizontal bar
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: 4,
                      color: Colors.brown.shade700,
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

// Gold coins sparkle dispersion animation
class CoinSparkleWidget extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  const CoinSparkleWidget({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    // 8 coins radiating outwards
    const count = 8;
    return Stack(
      clipBehavior: Clip.none,
      children: List.generate(count, (i) {
        final angle = (2 * pi / count) * i;
        final distance = progress * 65.0; // radiate up to 65 pixels
        final dx = distance * cos(angle);
        final dy = distance * sin(angle);
        
        // Coins wobble and fade out as progress approaches 1.0
        final opacity = (1.0 - progress).clamp(0.0, 1.0);
        final scale = 1.2 - progress * 0.4;
        
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(
            angle: progress * pi * 2.0 + i,
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity,
                child: const Text('🪙', style: TextStyle(fontSize: 22)),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// Market thatched roof and mango garland overlay
class MarketRoofAndGarlandOverlay extends StatelessWidget {
  const MarketRoofAndGarlandOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: CustomPaint(
        painter: MarketRoofPainter(),
      ),
    );
  }
}

class MarketRoofPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Draw thatched roof overlap at the top
    final fillPaint = Paint()
      ..color = const Color(0xFF8B5A2B) // Straw brown
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF5C3A21)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw thatched roof triangles/scallops
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, 18);
    
    // Draw wavy/scalloped thatch pattern
    double waveWidth = 24.0;
    for (double x = size.width; x >= 0; x -= waveWidth) {
      path.quadraticBezierTo(x - waveWidth / 2, 28, x - waveWidth, 18);
    }
    path.close();
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, outlinePaint);

    // Draw some straw texture lines inside the roof canopy
    final strawPaint = Paint()
      ..color = const Color(0xFFCD853F).withValues(alpha: 0.4)
      ..strokeWidth = 1.5;
    for (double x = 10; x < size.width; x += 15) {
      canvas.drawLine(Offset(x, 0), Offset(x - 5, 18), strawPaint);
      canvas.drawLine(Offset(x + 5, 0), Offset(x, 22), strawPaint);
    }

    // Draw a hanging garland rope
    final ropePaint = Paint()
      ..color = const Color(0xFF8E7C5A)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    final ropePath = Path();
    ropePath.moveTo(0, 15);
    // Draw hanging curves for garland rope
    double ropeSeg = size.width / 4;
    for (int i = 0; i < 4; i++) {
      double startX = i * ropeSeg;
      double endX = (i + 1) * ropeSeg;
      ropePath.quadraticBezierTo((startX + endX) / 2, 35, endX, 15);
    }
    canvas.drawPath(ropePath, ropePaint);

    // Draw some hanging mangoes 🥭 and leaves 🍃 along the rope curves
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    
    // We can place icons or emojis at the lowest points of the curves
    for (int i = 0; i < 4; i++) {
      double midX = (i + 0.5) * ropeSeg;
      double midY = 28.0;
      
      // Hanging leaf / mango
      textPainter.text = TextSpan(
        text: i % 2 == 0 ? '🍃' : '🥭',
        style: const TextStyle(fontSize: 16),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(midX - 8, midY - 4));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
