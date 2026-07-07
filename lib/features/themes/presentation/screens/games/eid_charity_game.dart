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

class EidCharityGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidCharityGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidCharityGame> createState() => _EidCharityGameState();
}

class _EidCharityGameState extends State<EidCharityGame>
    with TickerProviderStateMixin {
  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  // 3 items to place: Coins, Notes, Gift
  final List<Map<String, dynamic>> _charityItems = [
    {'id': 'coins', 'emoji': '🪙', 'label': 'කාසි', 'color': Colors.amber},
    {'id': 'notes', 'emoji': '💵', 'label': 'මුදල්', 'color': Colors.green},
    {'id': 'gift', 'emoji': '🎁', 'label': 'තෑග්ග', 'color': Colors.red},
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.12),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.12),
        ],
      );
    });
    ThemeSounds.play('audio/themes/eid_charity_prompt.mp3');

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

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  bool get _isCompleted => _droppedItems.length == 3;

  void _onItemDropped(String id) {
    if (_isCompleted) return;

    if (_droppedItems.contains(id)) return;

    setState(() {
      _droppedItems.add(id);
      _showError = false;
    });

    if (_isCompleted) {
      ThemeSounds.play('audio/themes/eid_charity_completed.mp3');
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/themes/eid_charity_coin_instruction.mp3');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! ඔයා ගොඩක් අයට උදව් කළා! සදකා දීමෙන් අපිට ගොඩක් පින් ලැබෙනවා. 🪙🎁🕌';
    }
    if (_showError) return _errorMsg;

    final remaining = 3 - _droppedItems.length;
    if (remaining == 3)
      return '🪙 දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න.';
    return '✨ නියමයි! තව දේවල් $remaining ක් පෙට්ටියට දාන්න!';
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
          // Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF80DEEA), // Soft cyan blue sky
                    Color(0xFFE0F2F1), // Very light teal sky
                    Color(0xFFFFF9C4), // Warm light yellow sun glow
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.6), width: 1.5),
                      ),
                      child: DragTarget<String>(
                        onWillAccept: (_) => !_isCompleted,
                        onAccept: (data) => _onItemDropped(data),
                        builder: (context, candidateData, rejectedData) {
                          final isHovering = candidateData.isNotEmpty;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isHovering
                                  ? Colors.teal.withOpacity(0.06)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: _buildCharityScene(size),
                          );
                        },
                      ),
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
                              color: Colors.teal.shade100, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  ThemeSounds.play('audio/themes/eid_charity_completed.mp3');
                                } else {
                                  ThemeSounds.play('audio/themes/eid_charity_prompt.mp3');
                                }
                              },
                              child: Image(image: AppAssets.image(
                                'assets/images/items_and_objects/fairy_guide.png'),
                                height: 58,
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
                                            : Colors.teal.shade200,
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
                                            : Colors.teal.shade900,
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

                // Draggable Tray Panel
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.16,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.6), width: 1.5),
                    ),
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                                      backgroundColor: Colors.teal.shade500,
                                      foregroundColor: Colors.white,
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
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _charityItems.map((item) {
                              final String id = item['id'] as String;
                              final bool isPlaced = _droppedItems.contains(id);

                              if (isPlaced) {
                                return const SizedBox(width: 70);
                              }

                              final Widget itemCard = Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.teal.shade300, width: 2),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2)),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(item['emoji'] as String,
                                        style: const TextStyle(fontSize: 32)),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['label'] as String,
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.teal.shade900),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );

                              return Draggable<String>(
                                data: id,
                                feedback: Material(
                                    color: Colors.transparent, child: itemCard),
                                childWhenDragging:
                                    Opacity(opacity: 0.3, child: itemCard),
                                child: MouseRegion(
                                    cursor: SystemMouseCursors.grab,
                                    child: itemCard),
                              );
                            }).toList(),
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

  Widget _buildCharityScene(Size size) {
    final hasCoins = _droppedItems.contains('coins');
    final hasNotes = _droppedItems.contains('notes');
    final hasGift = _droppedItems.contains('gift');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // Charity Box
            Positioned(
              bottom: h * 0.15,
              child: Container(
                width: w * 0.52,
                height: h * 0.45,
                decoration: BoxDecoration(
                  color: Colors.teal.shade50.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Colors.teal.shade300, width: 5),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.teal.shade200.withValues(alpha: 0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 6)),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Jar top lip
                    Container(
                      width: w * 0.35,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.teal.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Cute smiling face sticker
                    const Text('😊', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 6),
                    const Text(
                      '- සදකා -',
                      style: TextStyle(
                          color: Color(0xFF004D40),
                          fontSize: 20,
                          fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Charity Box',
                      style: TextStyle(
                          color: Color(0xFF00796B),
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            // Visual representations of dropped items
            if (hasCoins)
              Positioned(
                bottom: h * 0.55,
                child: const Text('🪙', style: TextStyle(fontSize: 48)),
              ),
            if (hasNotes)
              Positioned(
                bottom: h * 0.62,
                left: w * 0.4,
                child: const Text('💵', style: TextStyle(fontSize: 48)),
              ),
            if (hasGift)
              Positioned(
                bottom: h * 0.65,
                right: w * 0.4,
                child: const Text('🎁', style: TextStyle(fontSize: 54)),
              ),

            if (_isCompleted) ...[
              Positioned(
                top: h * 0.1,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (ctx, _) => Transform.scale(
                    scale: _glowAnim.value,
                    child: const Text('✨', style: TextStyle(fontSize: 60)),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
