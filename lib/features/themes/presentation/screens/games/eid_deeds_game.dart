import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/assets/app_assets.dart';

class EidDeedsGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidDeedsGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidDeedsGame> createState() => _EidDeedsGameState();
}

class _EidDeedsGameState extends State<EidDeedsGame>
    with TickerProviderStateMixin {
  final Set<String> _selectedDeeds = {};
  bool _showError = false;
  String _errorMsg = '';
  String _wrongDeedId = '';

  final List<Map<String, dynamic>> _deeds = [
    {
      'id': 'helping',
      'emoji': '🤲',
      'label': 'උදව් කිරීම (Helping)',
      'isGood': true,
      'desc': 'අම්මා තාත්තාට හෝ අසරණ අයට උපකාර කිරීම.',
    },
    {
      'id': 'sharing',
      'emoji': '🎁',
      'label': 'බෙදාහදා ගැනීම (Sharing)',
      'isGood': true,
      'desc': 'සෙල්ලම් බඩු හෝ කෑම මිතුරන් සමඟ බෙදා ගැනීම.',
    },
    {
      'id': 'fighting',
      'emoji': '❌',
      'label': 'රණ්ඩු වීම (Fighting)',
      'isGood': false,
      'desc': 'නරක පුරුද්දක්. හැමෝටම ආදරය කරන්න.',
    },
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        start: const Alignment(-0.45, -0.05),
        end: const Alignment(0.45, 0.35),
        targets: const [
          Alignment(-0.45, -0.05),
          Alignment(0.0, 0.15),
          Alignment(0.45, 0.35),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_deeds_prompt.mp3');

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  int get _goodDeedsCount => _deeds.where((d) => d['isGood']).length;
  bool get _isCompleted => _selectedDeeds.length == _goodDeedsCount;

  void _onDeedTap(Map<String, dynamic> deed) {
    if (_isCompleted) return;

    final String id = deed['id'] as String;
    final bool isGood = deed['isGood'] as bool;

    if (!isGood) {
      setState(() {
        _showError = true;
        _wrongDeedId = id;
        _errorMsg = '❌ අනේ! රණ්ඩු වීම නරක පුරුද්දක්! ❌';
      });
      ThemeSounds.play('audio/themes/eid_deeds_wrong.mp3');
      _shakeCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 3000), () {
        if (mounted) {
          setState(() {
            _showError = false;
            _wrongDeedId = '';
          });
        }
      });
      return;
    }

    if (_selectedDeeds.contains(id)) return;

    setState(() {
      _selectedDeeds.add(id);
      _showError = false;
    });

    if (_isCompleted) {
      ThemeSounds.play('audio/themes/eid_deeds_completed.mp3');
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/eid_deeds_correct.mp3');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! විශිෂ්ටයි! ඔයා රාමසාන් මාසයේ කරන්න ඕන යහපත් ක්‍රියා දෙකම නිවැරදිව තෝරාගත්තා! 🤲🎁✨';
    }
    if (_showError) return _errorMsg;
    return '🤲 රාමසාන් මාසයේදී අපි කරන්න ඕනේ යහපත් ක්‍රියා (Good Deeds) තෝරන්න!';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: Stack(
        children: [
          // Gentle background gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF80DEEA), // Soft sky cyan
                    Color(0xFFE1F5FE), // Light sky blue
                    Color(0xFFFFE082), // Warm early morning orange/yellow glow
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Cards Grid Area
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _deeds.map((deed) {
                        final String id = deed['id'] as String;
                        final bool isSelected = _selectedDeeds.contains(id);
                        final bool isWrong = _wrongDeedId == id;

                        return GestureDetector(
                          onTap: () => _onDeedTap(deed),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFE8F5E9)
                                  : isWrong 
                                      ? Colors.red.shade50
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2E7D32)
                                    : isWrong
                                        ? Colors.red.shade400
                                        : const Color(0xFFFFB74D),
                                width: isSelected || isWrong ? 4.0 : 2.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3)),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Large emoji on the left
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.green.shade100
                                        : isWrong
                                            ? Colors.red.shade100
                                            : const Color(0xFFF3E5F5),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(deed['emoji'] as String,
                                      style: const TextStyle(fontSize: 36)),
                                ),
                                const SizedBox(width: 16),
                                // Text details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        deed['label'] as String,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: isSelected
                                              ? Colors.green.shade800
                                              : const Color(0xFF311B92),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        deed['desc'] as String,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle_rounded,
                                      color: Colors.green, size: 28),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Brain Mascot Speech Bubble
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) AnimatedBuilder(
                  animation: _brainAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _brainAnim.value),
                    child: child,
                  ),
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.deepPurple.shade100, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  ThemeSounds.play('audio/themes/eid_deeds_completed.mp3');
                                } else if (_showError) {
                                  ThemeSounds.play('audio/themes/eid_deeds_wrong.mp3');
                                } else {
                                  ThemeSounds.play('audio/themes/eid_deeds_prompt.mp3');
                                }
                              },
                              child: Image(image: AppAssets.image(
                                'assets/images/items_and_objects/fairy_guide.png'),
                                height: 60,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧚',
                                    style: TextStyle(fontSize: 40)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: _showError
                                      ? const Color(0xFFFFEBEE)
                                      : _isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: _showError
                                        ? Colors.red.shade200
                                        : _isCompleted
                                            ? Colors.green.shade300
                                            : Colors.deepPurple.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
_speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFF311B92),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Button Tray
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    height: size.height * 0.12,
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: _isCompleted
                        ? Stack(
                            children: [
                              AutoNavigateOverlay(
                                  activity: widget.activity, module: widget.module),
                              ScaleTransition(
                                scale: _successAnim,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AvuruduCompletionScreen(
                                            completedActivity: widget.activity,
                                            module: widget.module,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.star_rounded, size: 24),
                                    label: const Text(
                                      'නියමයි! ඊළඟට යමු 🎉',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade500,
                                      foregroundColor: const Color(0xFF311B92),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      elevation: 6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              '👆 යහපත් ක්‍රියා දෙකට තට්ටු කරන්න!',
                              style: TextStyle(
                                  color: Colors.black45,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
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
