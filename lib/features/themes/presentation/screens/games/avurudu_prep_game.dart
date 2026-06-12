import 'dart:math' show cos, sin;
import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';


class AvuruduPrepGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduPrepGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduPrepGame> createState() => _AvuruduPrepGameState();
}

class _AvuruduPrepGameState extends State<AvuruduPrepGame>
    with TickerProviderStateMixin {
  int _stage = 1; // 1: Cleaning, 2: Painting, 3: Flower Pot Coloring
  final Set<String> _cleanedItems = {};

  // Stage 2: House Painting State
  Color _roofColor = Colors.grey.shade400;
  Color _wallsColor = Colors.grey.shade300;
  Color _doorColor = Colors.grey.shade400;
  Color _windowColor = Colors.grey.shade400;

  bool _roofPainted = false;
  bool _wallsPainted = false;
  bool _doorPainted = false;
  bool _windowPainted = false;

  Color _selectedColor = Colors.redAccent;

  // Stage 3: Flower Pot Coloring State (moved from old Temple Game)
  final Map<String, String> _referenceColors = {
    'left': 'pink',
    'center': 'red',
    'right': 'yellow',
  };

  final Map<String, String> _targetColors = {
    'left': 'grey',
    'center': 'grey',
    'right': 'grey',
  };

  bool _showStage3Error = false;
  String _stage3ErrorMsg = '';
  bool _stage3Completed = false;

  void _randomizeReferenceColors() {
    final colorsList = ['red', 'pink', 'yellow'];
    colorsList.shuffle();
    setState(() {
      _referenceColors['left'] = colorsList[0];
      _referenceColors['center'] = colorsList[1];
      _referenceColors['right'] = colorsList[2];
      
      _targetColors['left'] = 'grey';
      _targetColors['center'] = 'grey';
      _targetColors['right'] = 'grey';
      _stage3Completed = false;
      _showStage3Error = false;
    });
  }

  // Stage 1 items to clean
  final List<Map<String, dynamic>> _dustItems = [
    {
      'id': 'web',
      'emoji': '🕸️',
      'label': 'මකුළු දැල',
      'top': 25.0,
      'left': 45.0
    },
    {
      'id': 'dust',
      'emoji': '💨',
      'label': 'දූවිලි',
      'top': 85.0,
      'right': 40.0
    },
    {
      'id': 'leaf',
      'emoji': '🍂',
      'label': 'වියළි කොළ',
      'bottom': 30.0,
      'left': 90.0
    },
  ];

  // Stage 2 paint colors
  final List<Map<String, dynamic>> _paintColors = [
    {'name': 'රතු 🔴', 'color': Colors.redAccent},
    {'name': 'කහ 🟡', 'color': Colors.amber},
    {'name': 'තැඹිලි 🟠', 'color': Colors.orangeAccent},
    {'name': 'කොළ 🟢', 'color': Colors.lightGreen},
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    TtsHelper.speak('කොස්සෙන් කුණු අතුගාලා ගේ පිරිසිදු කරමු!');
    _randomizeReferenceColors();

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
    TtsHelper.stop();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _cleanItem(String id) {
    if (_cleanedItems.contains(id)) return;
    setState(() {
      _cleanedItems.add(id);
    });
    if (_cleanedItems.length == _dustItems.length) {
      TtsHelper.speak('නියමයි! ඔක්කොම කුණු අතුගාලා ඉවරයි! දැන් කැමති පාටක් තෝරලා ගෙදර බිත්ති, වහලය, දොර සහ ජනෙල් පාට කරමු!');
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {
            _stage = 2;
          });
        }
      });
    } else {
      TtsHelper.speak('හොඳයි! තව කුණු තියෙනවා, ඒවාත් අතුගාන්න.');
    }
  }

  void _checkCompletion() {
    if (_roofPainted && _wallsPainted && _doorPainted && _windowPainted) {
      TtsHelper.speak('විශිෂ්ටයි! ගෙදර පාට කරලා ඉවරයි! දැන් මල් පෝච්චිය පාට කරමු! වම් පැත්තේ තියෙන මල් පෝච්චියේ පාට වලට ගැලපෙන පරිදි දකුණු පැත්තේ මල් වලට පාට ඇදලා දාන්න.');
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _stage = 3;
          });
        }
      });
    }
  }

  void _onColorDropped(String flowerId, String color) {
    if (_stage3Completed) return;

    final correctColor = _referenceColors[flowerId];
    if (correctColor == color) {
      setState(() {
        _targetColors[flowerId] = color;
        _showStage3Error = false;

        // Check if completed
        if (_targetColors['left'] == _referenceColors['left'] &&
            _targetColors['center'] == _referenceColors['center'] &&
            _targetColors['right'] == _referenceColors['right']) {
          _stage3Completed = true;
          widget.activity.isCompleted = true;
          _successCtrl.forward();
          TtsHelper.speak('වාව්! දැන් අපේ ගෙදර හරිම ලස්සනයි!');
        } else {
          TtsHelper.speak('හොඳයි! ඊළඟ මලත් පාට කරමු!');
        }
      });
    } else {
      setState(() {
        _showStage3Error = true;
        _stage3ErrorMsg = '❌ ආයෙත් බලලා ලස්සන පාට දාමු!';
      });
      _shakeCtrl.forward(from: 0);
      TtsHelper.speak('අනේ වැරදියි! වම් පැත්තේ නියැදියේ තියෙන මලේ පාටම දකුණු පැත්තටත් දාන්න.');
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showStage3Error = false;
          });
        }
      });
    }
  }

  Color _getPetalColor(String colorName) {
    switch (colorName) {
      case 'red':
        return const Color(0xFFEF5350);
      case 'pink':
        return const Color(0xFFF48FB1);
      case 'yellow':
        return const Color(0xFFFFEE58);
      default:
        return const Color(0xFFE0E0E0);
    }
  }

  Color _getCenterColor(String colorName) {
    switch (colorName) {
      case 'red':
      case 'pink':
        return const Color(0xFFFFD54F);
      case 'yellow':
        return const Color(0xFFFFB74D);
      default:
        return const Color(0xFFBDBDBD);
    }
  }

  Widget _buildReferencePotCard() {
    return Container(
      width: 130,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade300, width: 2.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '👀',
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 110,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: PotStemsPainter(),
                  ),
                ),
                Positioned(
                  left: 110 * 0.2 - 16,
                  top: 120 * 0.3 - 16,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CustomPaint(
                      painter: CartoonFlowerPainter(
                        petalColor: _getPetalColor(_referenceColors['left']!),
                        centerColor: _getCenterColor(_referenceColors['left']!),
                        isColored: true,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 55 - 16,
                  top: 120 * 0.2 - 16,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CustomPaint(
                      painter: CartoonFlowerPainter(
                        petalColor: _getPetalColor(_referenceColors['center']!),
                        centerColor: _getCenterColor(_referenceColors['center']!),
                        isColored: true,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 110 * 0.8 - 16,
                  top: 120 * 0.3 - 16,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CustomPaint(
                      painter: CartoonFlowerPainter(
                        petalColor: _getPetalColor(_referenceColors['right']!),
                        centerColor: _getCenterColor(_referenceColors['right']!),
                        isColored: true,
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

  Widget _buildTargetPotCard() {
    return Container(
      width: 165,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200, width: 2.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '🎨',
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 150,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: PotStemsPainter(),
                  ),
                ),
                Positioned(
                  left: 150 * 0.2 - 20,
                  top: 140 * 0.3 - 20,
                  child: _buildFlowerTarget('left', size: 40),
                ),
                Positioned(
                  left: 75 - 20,
                  top: 140 * 0.2 - 20,
                  child: _buildFlowerTarget('center', size: 40),
                ),
                Positioned(
                  left: 150 * 0.8 - 20,
                  top: 140 * 0.3 - 20,
                  child: _buildFlowerTarget('right', size: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowerTarget(String flowerId, {required double size}) {
    final currentColor = _targetColors[flowerId]!;
    final isColored = currentColor != 'grey';

    return DragTarget<String>(
      onAcceptWithDetails: (details) {
        _onColorDropped(flowerId, details.data);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedScale(
          scale: isHovering ? 1.2 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: CartoonFlowerPainter(
                petalColor: _getPetalColor(currentColor),
                centerColor: _getCenterColor(currentColor),
                isColored: isColored,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaintBucket({required String id, required Color color}) {
    return Draggable<String>(
      data: id,
      feedback: Material(
        color: Colors.transparent,
        child: _buildPaintBucketUI(color, scale: 1.15),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildPaintBucketUI(color),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: _buildPaintBucketUI(color),
      ),
    );
  }

  Widget _buildPaintBucketUI(Color color, {double scale = 1.0}) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.4),
            width: 2,
          ),
        ),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  border: Border.all(color: Colors.grey.shade400, width: 2),
                ),
              ),
              Positioned(
                bottom: 2,
                child: Container(
                  width: 32,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(6),
                      bottomRight: Radius.circular(6),
                    ),
                  ),
                ),
              ),
              const Positioned(
                top: 2,
                child: Icon(Icons.format_paint_rounded,
                    size: 16, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Set<Color> get _usedColors {
    final colors = <Color>{};
    if (_roofPainted) colors.add(_roofColor);
    if (_wallsPainted) colors.add(_wallsColor);
    if (_doorPainted) colors.add(_doorColor);
    if (_windowPainted) colors.add(_windowColor);
    return colors;
  }

  void _selectNextAvailableColor() {
    final used = _usedColors;
    for (final item in _paintColors) {
      final Color color = item['color'] as Color;
      if (!used.contains(color)) {
        _selectedColor = color;
        return;
      }
    }
  }

  String get _speechText {
    if (_stage == 1) {
      if (_cleanedItems.length == _dustItems.length) {
        return '🧹 නියමයි! දැන් ගෙදර පාට කරමු!';
      }
      return '🧹 කොස්සෙන් කුණු අතුගාමු!';
    } else if (_stage == 2) {
      if (_roofPainted && _wallsPainted && _doorPainted && _windowPainted) {
        return '🎨 නියමයි! දැන් මල් පෝච්චිය පාට කරමු!';
      }
      return '🎨 ලස්සන පාට තෝරලා ගෙදර පාට කරමු!';
    } else {
      if (_stage3Completed) {
        return '🏡 වාව්! දැන් අපේ ගෙදර ලස්සනයි! 🏡✨';
      }
      if (_showStage3Error) {
        return _stage3ErrorMsg;
      }
      return '🌸 මලට ගැලපෙන පාට දාමු!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isCompleted = _stage == 3 && _stage3Completed;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE65100),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: const AvuruduGardenPainter(
                skyTopColor: Color(0xFFFFCC80),
                skyMidColor: Color(0xFFFFE0B2),
                skyBotColor: Color(0xFFFFF9C4),
                backHillTopColor: Color(0xFFC5E1A5),
                foreHillTopColor: Color(0xFFD4E157),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Game Play Area ───────────────────────────────────────
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.orange.shade200,
                          width: 2.0,
                        ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_stage == 1) ...[
                          // Room Backdrop (sweeping scene)
                          Positioned(
                            top: 10,
                            child: const Text(
                              '🏡',
                              style: TextStyle(fontSize: 32),
                            ),
                          ),
                          // Dusty items
                          ..._dustItems.map((item) {
                            final bool isCleaned =
                                _cleanedItems.contains(item['id']);
                            if (isCleaned) {
                              return const Positioned(
                                child: SizedBox.shrink(),
                              );
                            }

                            return Positioned(
                              top: item['top'],
                              bottom: item['bottom'],
                              left: item['left'],
                              right: item['right'],
                              child: DragTarget<String>(
                                onWillAcceptWithDetails: (details) {
                                  if (details.data == 'broom') {
                                    _cleanItem(item['id'] as String);
                                    return true;
                                  }
                                  return false;
                                },
                                onAcceptWithDetails: (details) {
                                  if (details.data == 'broom') {
                                    _cleanItem(item['id'] as String);
                                  }
                                },
                                builder:
                                    (context, candidateData, rejectedData) {
                                  final isHovering = candidateData.isNotEmpty;
                                  return AnimatedScale(
                                    scale: isHovering ? 1.3 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item['emoji'] as String,
                                          style: const TextStyle(fontSize: 48),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                        ] else if (_stage == 2) ...[
                          // Paint House Backdrop
                          Positioned(
                            top: 10,
                            child: const Text(
                              '🎨',
                              style: TextStyle(fontSize: 32),
                            ),
                          ),
                          // Composed Vector House in the center
                          Positioned(
                            top: 50,
                            bottom: 10,
                            left: 20,
                            right: 20,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Roof
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _roofColor = _selectedColor;
                                      _roofPainted = true;
                                      _selectNextAvailableColor();
                                      _checkCompletion();
                                    });
                                    if (!(_roofPainted && _wallsPainted && _doorPainted && _windowPainted)) {
                                      TtsHelper.speak('වහලය පාට කළා!');
                                    }
                                  },
                                  child: ClipPath(
                                    clipper: TriangleClipper(),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      width: 190,
                                      height: 70,
                                      color: _roofColor,
                                    ),
                                  ),
                                ),
                                // Walls, Door, and Window Stack
                                SizedBox(
                                  width: 170,
                                  height: 120,
                                  child: Stack(
                                    children: [
                                      // Walls
                                      Positioned.fill(
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _wallsColor = _selectedColor;
                                              _wallsPainted = true;
                                              _selectNextAvailableColor();
                                              _checkCompletion();
                                            });
                                            if (!(_roofPainted && _wallsPainted && _doorPainted && _windowPainted)) {
                                              TtsHelper.speak('බිත්ති පාට කළා!');
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 300),
                                            decoration: BoxDecoration(
                                              color: _wallsColor,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                bottomLeft: Radius.circular(12),
                                                bottomRight:
                                                    Radius.circular(12),
                                              ),
                                              border: Border.all(
                                                color: Colors.brown.shade400,
                                                width: 3,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Window
                                      Positioned(
                                        top: 25,
                                        left: 25,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _windowColor = _selectedColor;
                                              _windowPainted = true;
                                              _selectNextAvailableColor();
                                              _checkCompletion();
                                            });
                                            if (!(_roofPainted && _wallsPainted && _doorPainted && _windowPainted)) {
                                              TtsHelper.speak('ජනේලය පාට කළා!');
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 300),
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: _windowColor,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: Colors.brown.shade700,
                                                width: 2.5,
                                              ),
                                            ),
                                            child: Stack(
                                              children: [
                                                // Grid lines for windowpane
                                                Center(
                                                  child: Container(
                                                    width: 2.5,
                                                    color:
                                                        Colors.brown.shade700,
                                                  ),
                                                ),
                                                Center(
                                                  child: Container(
                                                    height: 2.5,
                                                    color:
                                                        Colors.brown.shade700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Door
                                      Positioned(
                                        bottom: 0,
                                        right: 25,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _doorColor = _selectedColor;
                                              _doorPainted = true;
                                              _selectNextAvailableColor();
                                              _checkCompletion();
                                            });
                                            if (!(_roofPainted && _wallsPainted && _doorPainted && _windowPainted)) {
                                              TtsHelper.speak('දොර පාට කළා!');
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 300),
                                            width: 45,
                                            height: 75,
                                            decoration: BoxDecoration(
                                              color: _doorColor,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                topRight: Radius.circular(8),
                                              ),
                                              border: Border.all(
                                                color: Colors.brown.shade700,
                                                width: 3,
                                              ),
                                            ),
                                            child: Stack(
                                              children: [
                                                // Door handle
                                                Positioned(
                                                  left: 8,
                                                  top: 32,
                                                  child: Container(
                                                    width: 7,
                                                    height: 7,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Colors.amber,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Stage 3: Flower Pot Coloring UI
                          Positioned(
                            top: 10,
                            child: const Text(
                              '🌸',
                              style: TextStyle(fontSize: 32),
                            ),
                          ),
                          Positioned(
                            top: 40,
                            bottom: 10,
                            left: 10,
                            right: 10,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildReferencePotCard(),
                                _buildTargetPotCard(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // ── Brain Mascot + Speech Bubble ────────────────────────
              AnimatedBuilder(
                animation: _brainAnim,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, _brainAnim.value),
                  child: child,
                ),
                child: AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(_showStage3Error ? _shakeAnim.value : 0, 0),
                    child: child,
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: Colors.orange.shade200,
                            width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          GestureDetector(onTap: () => TtsHelper.speak(_speechText), child: Image.asset('assets/images/brain_guide.png', height: 65,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Text('🧠',
                                  style: TextStyle(fontSize: 42)))),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? const Color(0xFFE8F5E9)
                                    : Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                                border: Border.all(
                                  color: isCompleted
                                      ? Colors.green.shade300
                                      : Colors.orange.shade200,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                _speechText,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isCompleted
                                      ? Colors.green[800]
                                      : const Color(0xFFE65100),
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

              // ── Bottom Panel (Draggables / Actions) ──────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Container(
                  height: size.height * 0.13,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AvuruduCompletionScreen(
                                    completedActivity: widget.activity,
                                    module: widget.module,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.star_rounded, size: 24),
                              label: const Text('නියමයි! ඊළඟට යමු 🎉',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber[500],
                                foregroundColor: const Color(0xFFE65100),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ),
                        )
                      : _stage == 1
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Draggable<String>(
                                  data: 'broom',
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: Text('🧹',
                                        style: TextStyle(fontSize: 60)),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.3,
                                    child: Text('🧹',
                                        style: TextStyle(fontSize: 48)),
                                  ),
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.grab,
                                    child: Text('🧹',
                                        style: TextStyle(fontSize: 48)),
                                  ),
                                ),
                              ],
                            )
                          : _stage == 2
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: _paintColors.map((item) {
                                    final Color color = item['color'] as Color;
                                    final bool isUsed = _usedColors.contains(color);
                                    final bool isSelected = _selectedColor == color;

                                    return GestureDetector(
                                      onTap: isUsed
                                          ? null
                                          : () {
                                              setState(() {
                                                _selectedColor = color;
                                              });
                                            },
                                      child: AnimatedScale(
                                        scale: isSelected ? 1.25 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        child: Opacity(
                                          opacity: isUsed ? 0.35 : 1.0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? color.withValues(alpha: 0.2)
                                                  : (isUsed ? Colors.grey.shade200 : Colors.white),
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(
                                                color: isSelected
                                                    ? color
                                                    : Colors.grey.shade300,
                                                width: 2.5,
                                              ),
                                              boxShadow: isSelected
                                                  ? [
                                                      BoxShadow(
                                                          color: color.withValues(
                                                              alpha: 0.25),
                                                          blurRadius: 5,
                                                          offset: const Offset(0, 2))
                                                    ]
                                                  : [
                                                      const BoxShadow(
                                                          color: Colors.black12,
                                                          blurRadius: 2,
                                                          offset: Offset(0, 1))
                                                    ],
                                            ),
                                            child: Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: isUsed ? Colors.grey : color,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: Colors.white,
                                                    width: 2.5),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 2,
                                                    offset: Offset(0, 1),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildPaintBucket(
                                        id: 'pink',
                                        color: const Color(0xFFD81B60)),
                                    _buildPaintBucket(
                                        id: 'red',
                                        color: const Color(0xFFE53935)),
                                    _buildPaintBucket(
                                        id: 'yellow',
                                        color: const Color(0xFFFFB300)),
                                  ],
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

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class CartoonFlowerPainter extends CustomPainter {
  final Color petalColor;
  final Color centerColor;
  final bool isColored;

  CartoonFlowerPainter({
    required this.petalColor,
    required this.centerColor,
    required this.isColored,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalRadius = size.width * 0.22;
    final centerRadius = size.width * 0.18;
    final distance = size.width * 0.26;

    final petalPaint = Paint()
      ..color = petalColor
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final centerPaint = Paint()
      ..color = centerColor
      ..style = PaintingStyle.fill;

    // Draw 5 petals
    for (int i = 0; i < 5; i++) {
      final double angle = (i * 2 * 3.1415926535) / 5 - (3.1415926535 / 2);
      final petalCenter = Offset(
        center.dx + distance * cos(angle),
        center.dy + distance * sin(angle),
      );
      canvas.drawCircle(petalCenter, petalRadius, petalPaint);
      canvas.drawCircle(petalCenter, petalRadius, strokePaint);
    }

    // Draw center
    canvas.drawCircle(center, centerRadius, centerPaint);
    canvas.drawCircle(center, centerRadius, strokePaint);

    // Cute sparkle/highlight
    if (isColored) {
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(center.dx - centerRadius * 0.3, center.dy - centerRadius * 0.3),
        centerRadius * 0.3,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CartoonFlowerPainter oldDelegate) =>
      oldDelegate.petalColor != petalColor ||
      oldDelegate.centerColor != centerColor ||
      oldDelegate.isColored != isColored;
}

class PotStemsPainter extends CustomPainter {
  final Color potColor;
  final Color stemColor;

  PotStemsPainter({
    this.potColor = const Color(0xFF8D6E63),
    this.stemColor = const Color(0xFF81C784),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stemPaint = Paint()
      ..color = stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final potPaint = Paint()
      ..color = potColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Draw Stems
    final leftPath = Path()
      ..moveTo(w / 2, h * 0.7)
      ..quadraticBezierTo(w * 0.3, h * 0.55, w * 0.2, h * 0.32);
    canvas.drawPath(leftPath, stemPaint);

    final centerPath = Path()
      ..moveTo(w / 2, h * 0.7)
      ..lineTo(w / 2, h * 0.22);
    canvas.drawPath(centerPath, stemPaint);

    final rightPath = Path()
      ..moveTo(w / 2, h * 0.7)
      ..quadraticBezierTo(w * 0.7, h * 0.55, w * 0.8, h * 0.32);
    canvas.drawPath(rightPath, stemPaint);

    // Draw Pot Body
    final potPath = Path()
      ..moveTo(w * 0.38, h * 0.72)
      ..lineTo(w * 0.62, h * 0.72)
      ..lineTo(w * 0.58, h * 0.92)
      ..lineTo(w * 0.42, h * 0.92)
      ..close();
    canvas.drawPath(potPath, potPaint);
    canvas.drawPath(potPath, borderPaint);

    // Draw Pot Rim
    final rimRect = Rect.fromLTRB(w * 0.34, h * 0.67, w * 0.66, h * 0.72);
    final rimRRect = RRect.fromRectAndRadius(rimRect, const Radius.circular(4));
    canvas.drawRRect(rimRRect, potPaint);
    canvas.drawRRect(rimRRect, borderPaint);
    
    // Pot decoration wave
    final decoPaint = Paint()
      ..color = const Color(0xFF5D4037).withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final decoPath = Path()
      ..moveTo(w * 0.4, h * 0.8)
      ..quadraticBezierTo(w * 0.5, h * 0.83, w * 0.6, h * 0.8);
    canvas.drawPath(decoPath, decoPaint);
  }

  @override
  bool shouldRepaint(covariant PotStemsPainter oldDelegate) => false;
}
