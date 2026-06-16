import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

class EidIftarGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidIftarGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidIftarGame> createState() => _EidIftarGameState();
}

class _EidIftarGameState extends State<EidIftarGame>
    with TickerProviderStateMixin {
  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  // 3 items to place: Dates, Water, Fruits
  final List<Map<String, dynamic>> _iftarFoods = [
    {'id': 'dates', 'emoji': '🌴', 'label': 'රටඉඳි', 'color': Colors.brown},
    {
      'id': 'water',
      'emoji': '💧',
      'label': 'වතුර වීදුරුව',
      'color': Colors.blue
    },
    {
      'id': 'fruits',
      'emoji': '🍉',
      'label': 'පළතුරු පිඟාන',
      'color': Colors.red
    },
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
    ThemeSounds.play('audio/eid_iftar_prompt.mp3');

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
    TtsHelper.stop();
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
      ThemeSounds.play('audio/eid_iftar_completed.mp3');
      _successCtrl.forward();
    } else {
      ThemeSounds.play('audio/eid_iftar_correct.mp3');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! ඉෆ්තාර් මේසය සූදානම් කරලා ඉවරයි! දැන් පවුලේ සැමට එකතු වෙලා උපවාසය අවසන් කරන්න පුළුවන්. 🍉💧🌴🏡';
    }
    if (_showError) return _errorMsg;

    final remaining = 3 - _droppedItems.length;
    if (remaining == 3)
      return '🍽️ උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පලතුරු එකතු කරමු!';
    return '✨ නියමයි! තව කෑම වර්ග $remaining ක් මේසය මත තියන්න!';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.orange.shade900,
      ),
      body: Stack(
        children: [
          // Gentle warm dining room background painter
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF3E0),
                    Color(0xFFFFE0B2),
                  ],
                ),
              ),
            ),
          ),

          // Play Area (Dining Table)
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
                                  ? Colors.orange.withOpacity(0.06)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: _buildDiningScene(size),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Brain Mascot Speech Bubble
                AnimatedBuilder(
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
                              color: Colors.orange.shade100, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  ThemeSounds.play('audio/eid_iftar_completed.mp3');
                                } else {
                                  ThemeSounds.play('audio/eid_iftar_prompt.mp3');
                                }
                              },
                              child: Image.asset(
                                'assets/images/fairy_guide.png',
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
                                            : Colors.orange.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: HighlightedTtsText(
                                  text: _speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : Colors.orange.shade900,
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
                                      backgroundColor: Colors.amber.shade500,
                                      foregroundColor: Colors.orange.shade900,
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
                            children: _iftarFoods.map((item) {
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
                                      color: Colors.orange.shade300, width: 2),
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
                                          color: Colors.orange.shade900),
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

  Widget _buildDiningScene(Size size) {
    final hasDates = _droppedItems.contains('dates');
    final hasWater = _droppedItems.contains('water');
    final hasFruits = _droppedItems.contains('fruits');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // Outline of table
            Positioned(
              bottom: h * 0.12,
              child: Container(
                width: w * 0.76,
                height: h * 0.45,
                decoration: BoxDecoration(
                  color: Colors.brown.shade400,
                  borderRadius:
                      BorderRadius.all(Radius.elliptical(w * 0.38, h * 0.225)),
                  border: Border.all(color: Colors.brown.shade800, width: 6),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 6)),
                  ],
                ),
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Main Plate in center
                    Container(
                      width: w * 0.40,
                      height: h * 0.25,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.orange.shade100, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: !_isCompleted && _droppedItems.isEmpty
                          ? const Text(
                              'කෑම මේසයට ඇදලා දාන්න',
                              style: TextStyle(
                                  color: Colors.black26,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),

            // Draggables placed on the table
            if (hasDates)
              Positioned(
                bottom: h * 0.24,
                left: w * 0.36,
                child: const Text('🌴', style: TextStyle(fontSize: 48)),
              ),
            if (hasWater)
              Positioned(
                bottom: h * 0.32,
                left: w * 0.48,
                child: const Text('💧', style: TextStyle(fontSize: 48)),
              ),
            if (hasFruits)
              Positioned(
                bottom: h * 0.18,
                left: w * 0.46,
                child: const Text('🍉', style: TextStyle(fontSize: 54)),
              ),

            // Lit Lanterns hanging from the ceiling when completed
            if (_isCompleted) ...[
              Positioned(
                top: 10,
                left: w * 0.2,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (ctx, _) => Transform.scale(
                    scale: _glowAnim.value,
                    child: const Text('🏮', style: TextStyle(fontSize: 42)),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: w * 0.2,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (ctx, _) => Transform.scale(
                    scale: _glowAnim.value,
                    child: const Text('🏮', style: TextStyle(fontSize: 42)),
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
