import 'dart:math' show cos, sin;
import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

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
  int _stage =
      1; // 1: Cleaning, 2: Room Arranging, 3: Painting, 4: Flower Pot Coloring
  final Set<String> _cleanedItems = {};

  // Stage 2: Room Arranging State
  bool _leftChairPlaced = false;
  bool _rightChairPlaced = false;
  bool _vasePlaced = false;
  bool _flowersPlaced = false;
  String? _selectedRoomItemId;

  // Stage 2: House Painting State
  Color _roofColor = Colors.grey.shade400;
  Color _wallsColor = Colors.grey.shade300;
  Color _doorColor = Colors.grey.shade400;
  Color _windowColor = Colors.grey.shade400;

  bool _roofPainted = false;
  bool _wallsPainted = false;
  bool _doorPainted = false;
  bool _windowPainted = false;

  Color? _selectedColor;

  // Stage 3: Flower Pot Coloring State (moved from old Temple Game)
  final Map<String, String> _referenceColors = {
    'left': 'blue',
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
    final colorsList = ['red', 'blue', 'yellow'];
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

  // Stage 1 items to clean (inside the home)
  final List<Map<String, dynamic>> _dustItems = [
    {
      'id': 'web',
      'emoji': '🕸️',
      'label': 'මකුළු දැල',
      'top': 15.0,
      'left': 25.0
    },
    {
      'id': 'tissue',
      'emoji': '🧻',
      'label': 'ටිෂූ කඩදාසි',
      'bottom': 60.0,
      'right': 60.0
    },
    {
      'id': 'toffee',
      'emoji': '🍬',
      'label': 'ටොෆී කොළ',
      'bottom': 20.0,
      'left': 110.0
    },
  ];

  // Stage 2 paint colors
  final List<Map<String, dynamic>> _paintColors = [
    {'name': 'රතු 🔴', 'color': Colors.redAccent},
    {'name': 'කහ 🟡', 'color': Colors.amber},
    {'name': 'තැඹිලි 🟠', 'color': Colors.orangeAccent},
    {'name': 'කොළ 🟢', 'color': Colors.lightGreen},
  ];

  int _paintStep = 1; // 1: Roof, 2: Walls, 3: Door, 4: Window
  bool _isBrushAnimating = false;
  Color _brushColor = Colors.transparent;

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  late AnimationController _brushAnimCtrl;
  late Animation<Alignment> _brushAlignmentAnim;
  late Animation<double> _brushRotationAnim;
  late Animation<double> _brushScaleAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      TtsHelper.speak(
          'ගේ ඇතුලේ තියෙන ටොෆී කොළ, ටිෂූ කඩදාසි සහ මකුළු දැල් අතුගාලා ගේ පිරිසිදු කරමු!');
    });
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

    _brushAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _brushAlignmentAnim = AlignmentTween(
      begin: const Alignment(0.0, 1.2),
      end: const Alignment(0.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuad),
    ));

    _brushRotationAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 4),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.3), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.3, end: 0.3), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.3, end: -0.2), weight: 1.5),
      TweenSequenceItem(tween: Tween(begin: -0.2, end: 0.0), weight: 1.5),
    ]).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: Curves.easeInOut,
    ));

    _brushScaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 4),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 2),
    ]).animate(CurvedAnimation(
      parent: _brushAnimCtrl,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _brushAnimCtrl.dispose();
    super.dispose();
  }

  void _cleanItem(String id) {
    if (_cleanedItems.contains(id)) return;
    setState(() {
      _cleanedItems.add(id);
    });
    if (_cleanedItems.length == _dustItems.length) {
      TtsHelper.speak(
          'නියමයි! ඔක්කොම කුණු අතුගාලා ඉවරයි! දැන් අපි සාලයේ මේස පුටු සකසලා මල් බඳුන තියමු!');
      Future.delayed(const Duration(milliseconds: 1500), () {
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

  void _startBrushAnimation(
      Alignment targetAlignment, Color color, VoidCallback onComplete) {
    setState(() {
      _isBrushAnimating = true;
      _brushColor = color;

      _brushAlignmentAnim = AlignmentTween(
        begin: const Alignment(0.0, 1.2),
        end: targetAlignment,
      ).animate(CurvedAnimation(
        parent: _brushAnimCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutQuad),
      ));
    });

    _brushAnimCtrl.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _isBrushAnimating = false;
        });
        onComplete();
      }
    });
  }

  void _checkCompletion() {
    if (_roofPainted && _wallsPainted && _doorPainted && _windowPainted) {
      TtsHelper.speak(
          'විශිෂ්ටයි! ගෙදර පාට කරලා ඉවරයි! දැන් මල් පෝච්චිය පාට කරමු! වම් පැත්තේ තියෙන මල් පෝච්චියේ පාට වලට ගැලපෙන පරිදි දකුණු පැත්තේ මල් වලට පාට ඇදලා දාන්න.');
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _stage = 4;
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
      TtsHelper.speak(
          'අනේ වැරදියි! වම් පැත්තේ නියැදියේ තියෙන මලේ පාටම දකුණු පැත්තටත් දාන්න.');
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
      case 'blue':
        return const Color(0xFF29B6F6);
      case 'yellow':
        return const Color(0xFFFFEE58);
      default:
        return const Color(0xFFE0E0E0);
    }
  }

  Color _getCenterColor(String colorName) {
    switch (colorName) {
      case 'red':
      case 'blue':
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
                        centerColor:
                            _getCenterColor(_referenceColors['center']!),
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
                        centerColor:
                            _getCenterColor(_referenceColors['right']!),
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
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.rotate(
                angle: -0.5,
                child: Icon(Icons.brush_rounded, size: 22, color: color),
              ),
              const SizedBox(height: 2),
              Container(
                width: 20,
                height: 5,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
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

  int get _roomStep {
    if (!_leftChairPlaced) return 1;
    if (!_rightChairPlaced) return 2;
    if (!_vasePlaced) return 3;
    if (!_flowersPlaced) return 4;
    return 5;
  }

  void _onRoomItemPlaced(String id) {
    final step = _roomStep;
    if (step == 1 && id != 'left_chair') {
      TtsHelper.speak('මුලින්ම වම් පැත්තේ පුටුව මේසය ළඟින් තියමු!');
      return;
    }
    if (step == 2 && id != 'right_chair') {
      TtsHelper.speak('දැන් දකුණු පැත්තේ පුටුව මේසය ළඟින් තියමු!');
      return;
    }
    if (step == 3 && id != 'vase') {
      TtsHelper.speak('ඊළඟට මල් වාස් එක මේසය මැදින් තියමු!');
      return;
    }
    if (step == 4 && id != 'flowers') {
      TtsHelper.speak('අන්තිමට මල් වාස් එකට මල් ටික දාමු!');
      return;
    }

    setState(() {
      if (id == 'left_chair') _leftChairPlaced = true;
      if (id == 'right_chair') _rightChairPlaced = true;
      if (id == 'vase') _vasePlaced = true;
      if (id == 'flowers') _flowersPlaced = true;
      _selectedRoomItemId = null;
    });

    final nextStep = _roomStep;
    if (nextStep == 2) {
      TtsHelper.speak(
          'නියමයි! වම් පැත්තේ පුටුව තිබ්බා. දැන් දකුණු පැත්තේ පුටුව මේසය ළඟින් තියමු!');
    } else if (nextStep == 3) {
      TtsHelper.speak(
          'නියමයි! පුටු දෙකම සකස් කළා. දැන් මල් වාස් එක මේසය මැදින් තියමු!');
    } else if (nextStep == 4) {
      TtsHelper.speak('නියමයි! දැන් අන්තිමට මල් වාස් එකට ලස්සන මල් ටික දාමු!');
    } else if (nextStep == 5) {
      TtsHelper.speak('ලස්සනයි! සාලය සකස් කරලා ඉවරයි. දැන් ගෙදර පාට කරමු!');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _stage = 3;
            _paintStep = 1;
            _selectedColor = null;
          });
          TtsHelper.speak(
              'වහලය පාට කරමු. වහලය ළඟ තියෙන එරබදු මල් දිහා බලලා, වහලයට රතු පාට තෝරාගන්න!');
        }
      });
    }
  }

  Widget _buildDraggableRoomItem(String id, String emoji, String label) {
    final isSelected = _selectedRoomItemId == id;
    final childWidget = Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isSelected ? Colors.amber.shade200 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.amber.shade700 : Colors.orange.shade100,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 32)),
      ),
    );

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_selectedRoomItemId == id) {
            _selectedRoomItemId = null;
          } else {
            _selectedRoomItemId = id;
          }
        });
      },
      child: Draggable<String>(
        data: id,
        feedback: Material(
          color: Colors.transparent,
          child: Opacity(
            opacity: 0.8,
            child: childWidget,
          ),
        ),
        childWhenDragging: const Opacity(
          opacity: 0.2,
          child: SizedBox(width: 50, height: 50),
        ),
        child: childWidget,
      ),
    );
  }

  Widget _buildRoomArrangingStage(Size size) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Room Backdrop without sofa
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: CustomPaint(
                painter: RoomInteriorPainter(showSofa: false),
              ),
            ),
          ),

          // Table
          Positioned(
            bottom: 60,
            left: size.width * 0.15,
            right: size.width * 0.15,
            height: 100,
            child: CustomPaint(
              painter: DiningTablePainter(),
            ),
          ),

          // Left Chair Target
          Positioned(
            bottom: 80,
            left: size.width * 0.18 - 55,
            width: 50,
            height: 80,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  details.data == 'left_chair',
              onAcceptWithDetails: (details) => _onRoomItemPlaced('left_chair'),
              builder: (context, candidate, rejected) {
                return GestureDetector(
                  onTap: () {
                    if (_selectedRoomItemId == 'left_chair') {
                      _onRoomItemPlaced('left_chair');
                    }
                  },
                  child: _leftChairPlaced
                      ? const Center(
                          child: Text('🪑', style: TextStyle(fontSize: 48)),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.orange.shade300, width: 2),
                            borderRadius: BorderRadius.circular(10),
                            color: candidate.isNotEmpty
                                ? Colors.orange.shade100.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                          child: const Center(
                            child: Text('🪑',
                                style: TextStyle(
                                    fontSize: 48, color: Colors.black26)),
                          ),
                        ),
                );
              },
            ),
          ),

          // Right Chair Target
          Positioned(
            bottom: 80,
            right: size.width * 0.18 - 55,
            width: 50,
            height: 80,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  details.data == 'right_chair',
              onAcceptWithDetails: (details) =>
                  _onRoomItemPlaced('right_chair'),
              builder: (context, candidate, rejected) {
                return GestureDetector(
                  onTap: () {
                    if (_selectedRoomItemId == 'right_chair') {
                      _onRoomItemPlaced('right_chair');
                    }
                  },
                  child: _rightChairPlaced
                      ? const Center(
                          child: Text('🪑', style: TextStyle(fontSize: 48)),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.orange.shade300, width: 2),
                            borderRadius: BorderRadius.circular(10),
                            color: candidate.isNotEmpty
                                ? Colors.orange.shade100.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                          child: const Center(
                            child: Text('🪑',
                                style: TextStyle(
                                    fontSize: 48, color: Colors.black26)),
                          ),
                        ),
                );
              },
            ),
          ),

          // Vase Target
          Positioned(
            bottom: 155,
            left: size.width * 0.28,
            right: size.width * 0.28,
            height: 60,
            child: DragTarget<String>(
              onWillAcceptWithDetails: (details) =>
                  (!_vasePlaced && details.data == 'vase') ||
                  (_vasePlaced && !_flowersPlaced && details.data == 'flowers'),
              onAcceptWithDetails: (details) => _onRoomItemPlaced(details.data),
              builder: (context, candidate, rejected) {
                return GestureDetector(
                  onTap: () {
                    if (!_vasePlaced && _selectedRoomItemId == 'vase') {
                      _onRoomItemPlaced('vase');
                    } else if (_vasePlaced &&
                        !_flowersPlaced &&
                        _selectedRoomItemId == 'flowers') {
                      _onRoomItemPlaced('flowers');
                    }
                  },
                  child: _vasePlaced
                      ? Center(
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              SizedBox(
                                width: 50,
                                height: 60,
                                child: CustomPaint(
                                  painter: BeautifulVasePainter(),
                                ),
                              ),
                              if (_flowersPlaced) ...[
                                // Left flower (pink cherry blossom)
                                Positioned(
                                  top: -28,
                                  left: -12,
                                  child: Transform.rotate(
                                    angle: -0.3,
                                    child: const Text('🌸',
                                        style: TextStyle(fontSize: 28)),
                                  ),
                                ),
                                // Right flower (tulip)
                                Positioned(
                                  top: -26,
                                  right: -12,
                                  child: Transform.rotate(
                                    angle: 0.3,
                                    child: const Text('🌷',
                                        style: TextStyle(fontSize: 28)),
                                  ),
                                ),
                                // Center-back flower (sunflower)
                                const Positioned(
                                  top: -40,
                                  child: Text('🌻',
                                      style: TextStyle(fontSize: 32)),
                                ),
                                // Center-front flower (rose)
                                const Positioned(
                                  top: -18,
                                  child: Text('🌹',
                                      style: TextStyle(fontSize: 26)),
                                ),
                                // Little decorative blossoms/leaves/hibiscus
                                Positioned(
                                  top: -20,
                                  left: -6,
                                  child: const Text('🌿',
                                      style: TextStyle(fontSize: 18)),
                                ),
                                Positioned(
                                  top: -20,
                                  right: -6,
                                  child: const Text('🌿',
                                      style: TextStyle(fontSize: 18)),
                                ),
                                Positioned(
                                  top: -10,
                                  left: 8,
                                  child: const Text('🌼',
                                      style: TextStyle(fontSize: 20)),
                                ),
                                Positioned(
                                  top: -10,
                                  right: 8,
                                  child: const Text('🌺',
                                      style: TextStyle(fontSize: 20)),
                                ),
                              ],
                              if (!_flowersPlaced && candidate.isNotEmpty)
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.pink.shade100
                                        .withValues(alpha: 0.5),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.pink.shade300, width: 2),
                                  ),
                                ),
                            ],
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.orange.shade300, width: 2),
                            shape: BoxShape.circle,
                            color: candidate.isNotEmpty
                                ? Colors.orange.shade100.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 40,
                              height: 50,
                              child: Opacity(
                                opacity: 0.3,
                                child: CustomPaint(
                                  painter: BeautifulVasePainter(),
                                ),
                              ),
                            ),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String get _speechText {
    if (_stage == 1) {
      if (_cleanedItems.length == _dustItems.length) {
        return '🧹 නියමයි! දැන් සාලයේ මේස පුටු සකසලා මල් බඳුන තියමු!';
      }
      return '🧹 ටොෆී කොළ, ටිෂූ කඩදාසි, මකුළු දැල් අතුගාමු!';
    } else if (_stage == 2) {
      final step = _roomStep;
      if (step == 1) {
        return '🪑 සාලය ලස්සනට සකසමු! මුලින්ම වම් පැත්තේ තියෙන පුටුව මේසය ළඟින් තියමු!';
      } else if (step == 2) {
        return '🪑 දැන් දකුණු පැත්තේ තියෙන පුටුව මේසය ළඟින් තියමු!';
      } else if (step == 3) {
        return '🏺 ඊළඟට මල් වාස් එක මේසය මැදින් තියමු!';
      } else if (step == 4) {
        return '🌸 අන්තිමට මල් වාස් එකට මල් ටික දාමු!';
      }
      return '🎨 නියමයි! සාලය සකස් කරලා ඉවරයි. දැන් ගෙදර පාට කරමු!';
    } else if (_stage == 3) {
      if (_paintStep == 1) {
        return '🎨 වහලය පාට කරමු. වහලය ළඟ තියෙන එරබදු මල් දිහා බලලා, වහලයට රතු පාට තෝරාගන්න!';
      } else if (_paintStep == 2) {
        return '🎨 දැන් බිත්ති පාට කරමු. බිත්තිවලට කහ පාට තෝරාගන්න!';
      } else if (_paintStep == 3) {
        return '🎨 දැන් දොර පාට කරමු. දොරට තැඹිලි පාට තෝරාගන්න!';
      } else if (_paintStep == 4) {
        return '🎨 අවසාන වශයෙන් ජනේලය පාට කරමු. ජනේලයට කොළ පාට තෝරාගන්න!';
      }
      return '🎨 නියමයි! දැන් මල් පෝච්චිය පාට කරමු!';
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
    final bool isCompleted = _stage == 4 && _stage3Completed;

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
          const Positioned.fill(
            child: CustomPaint(
              painter: AvuruduGardenPainter(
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
                        color: _stage == 1
                            ? Colors.transparent
                            : Colors.white.withValues(alpha: 0.7),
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
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(24)),
                                child: CustomPaint(
                                  painter: RoomInteriorPainter(),
                                ),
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
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            item['emoji'] as String,
                                            style:
                                                const TextStyle(fontSize: 48),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),
                          ] else if (_stage == 2) ...[
                            _buildRoomArrangingStage(size),
                          ] else if (_stage == 3) ...[
                            // Paint House Backdrop
                            const Positioned(
                              top: 10,
                              child: Text(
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
                                    onTap: _isBrushAnimating
                                        ? null
                                        : () {
                                            if (_paintStep != 1) {
                                              TtsHelper.speak(
                                                  'මුලින්ම වහලය පාට කරමු!');
                                              return;
                                            }
                                            if (_selectedColor !=
                                                Colors.redAccent) {
                                              TtsHelper.speak(
                                                  'වහලයට ගැලපෙන රතු පාට තෝරමු!');
                                              return;
                                            }
                                            _startBrushAnimation(
                                              const Alignment(0.0, -0.45),
                                              Colors.redAccent,
                                              () {
                                                setState(() {
                                                  _roofColor = Colors.redAccent;
                                                  _roofPainted = true;
                                                  _paintStep = 2;
                                                  _selectedColor = null;
                                                });
                                                TtsHelper.speak(
                                                    'වහලය පාට කළා! දැන් බිත්ති පාට කරමු. බිත්තිවලට කහ පාට තෝරාගන්න!');
                                              },
                                            );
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
                                            onTap: _isBrushAnimating
                                                ? null
                                                : () {
                                                    if (_paintStep < 2) {
                                                      TtsHelper.speak(
                                                          'මුලින්ම වහලය පාට කරමු!');
                                                      return;
                                                    }
                                                    if (_paintStep != 2) {
                                                      TtsHelper.speak(
                                                          'දැන් බිත්ති පාට කරමු!');
                                                      return;
                                                    }
                                                    if (_selectedColor !=
                                                        Colors.amber) {
                                                      TtsHelper.speak(
                                                          'බිත්තිවලට කහ පාට තෝරමු!');
                                                      return;
                                                    }
                                                    _startBrushAnimation(
                                                      const Alignment(
                                                          0.0, 0.25),
                                                      Colors.amber,
                                                      () {
                                                        setState(() {
                                                          _wallsColor =
                                                              Colors.amber;
                                                          _wallsPainted = true;
                                                          _paintStep = 3;
                                                          _selectedColor = null;
                                                        });
                                                        TtsHelper.speak(
                                                            'බිත්ති පාට කළා! දැන් දොර පාට කරමු. දොරට තැඹිලි පාට තෝරාගන්න!');
                                                      },
                                                    );
                                                  },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              decoration: BoxDecoration(
                                                color: _wallsColor,
                                                borderRadius:
                                                    const BorderRadius.only(
                                                  bottomLeft:
                                                      Radius.circular(12),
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
                                            onTap: _isBrushAnimating
                                                ? null
                                                : () {
                                                    if (_paintStep < 4) {
                                                      if (_paintStep == 1) {
                                                        TtsHelper.speak(
                                                            'මුලින්ම වහලය පාට කරමු!');
                                                      } else if (_paintStep ==
                                                          2) {
                                                        TtsHelper.speak(
                                                            'දැන් බිත්ති පාට කරමු!');
                                                      } else {
                                                        TtsHelper.speak(
                                                            'දැන් දොර පාට කරමු!');
                                                      }
                                                      return;
                                                    }
                                                    if (_paintStep != 4) {
                                                      TtsHelper.speak(
                                                          'දැන් ජනේලය පාට කරමු!');
                                                      return;
                                                    }
                                                    if (_selectedColor !=
                                                        Colors.lightGreen) {
                                                      TtsHelper.speak(
                                                          'ජනේලයට කොළ පාට තෝරමු!');
                                                      return;
                                                    }
                                                    _startBrushAnimation(
                                                      const Alignment(
                                                          -0.25, 0.15),
                                                      Colors.lightGreen,
                                                      () {
                                                        setState(() {
                                                          _windowColor =
                                                              Colors.lightGreen;
                                                          _windowPainted = true;
                                                          _paintStep = 5;
                                                        });
                                                        _checkCompletion();
                                                      },
                                                    );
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
                                            onTap: _isBrushAnimating
                                                ? null
                                                : () {
                                                    if (_paintStep < 3) {
                                                      TtsHelper.speak(_paintStep ==
                                                              1
                                                          ? 'මුලින්ම වහලය පාට කරමු!'
                                                          : 'දැන් බිත්ති පාට කරමු!');
                                                      return;
                                                    }
                                                    if (_paintStep != 3) {
                                                      TtsHelper.speak(
                                                          'දැන් දොර පාට කරමු!');
                                                      return;
                                                    }
                                                    if (_selectedColor !=
                                                        Colors.orangeAccent) {
                                                      TtsHelper.speak(
                                                          'දොරට තැඹිලි පාට තෝරමු!');
                                                      return;
                                                    }
                                                    _startBrushAnimation(
                                                      const Alignment(
                                                          0.22, 0.32),
                                                      Colors.orangeAccent,
                                                      () {
                                                        setState(() {
                                                          _doorColor = Colors
                                                              .orangeAccent;
                                                          _doorPainted = true;
                                                          _paintStep = 4;
                                                          _selectedColor = null;
                                                        });
                                                        TtsHelper.speak(
                                                            'දොර පාට කළා! දැන් ජනේලය පාට කරමු. ජනේලයට කොළ පාට තෝරාගන්න!');
                                                      },
                                                    );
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
                            const Positioned(
                              top: 10,
                              child: Text(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildReferencePotCard(),
                                  _buildTargetPotCard(),
                                ],
                              ),
                            ),
                          ],
                          if (_isBrushAnimating)
                            AnimatedBuilder(
                              animation: _brushAnimCtrl,
                              builder: (context, child) {
                                return Align(
                                  alignment: _brushAlignmentAnim.value,
                                  child: Transform.scale(
                                    scale: _brushScaleAnim.value,
                                    child: Transform.rotate(
                                      angle: _brushRotationAnim.value,
                                      child: SizedBox(
                                        width: 60,
                                        height: 60,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  color: _brushColor.withValues(
                                                      alpha: 0.6),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                            const Text(
                                              '🖌️',
                                              style: TextStyle(fontSize: 48),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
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
                      offset:
                          Offset(_showStage3Error ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      child: GestureDetector(
                        onTap: () => TtsHelper.speak(_speechText),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.orange.shade200, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Image.asset('assets/images/fairy_guide.png',
                                  height: 65,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 42))),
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
                                  child: HighlightedTtsText(
                                    text: _speechText,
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
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.5),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (!_leftChairPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'left_chair',
                                                '🪑',
                                                'වම් පුටුව'),
                                            const SizedBox(height: 4),
                                            const Text('වම් පුටුව',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (!_rightChairPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'right_chair',
                                                '🪑',
                                                'දකුණු පුටුව'),
                                            const SizedBox(height: 4),
                                            const Text('දකුණු පුටුව',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (!_vasePlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'vase', '🏺', 'මල් බඳුන'),
                                            const SizedBox(height: 4),
                                            const Text('මල් බඳුන',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                      if (_vasePlaced && !_flowersPlaced)
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildDraggableRoomItem(
                                                'flowers', '🌸', 'මල්'),
                                            const SizedBox(height: 4),
                                            const Text('මල්',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),
                                    ],
                                  )
                                : _stage == 3
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: _paintColors.map((item) {
                                          final Color color =
                                              item['color'] as Color;
                                          final bool isUsed =
                                              _usedColors.contains(color);
                                          final bool isSelected =
                                              _selectedColor == color;

                                          return GestureDetector(
                                            onTap: isUsed
                                                ? null
                                                : () {
                                                    setState(() {
                                                      _selectedColor = color;
                                                    });
                                                    final name =
                                                        item['name'] as String;
                                                    final cleanName = name
                                                        .replaceAll(
                                                            RegExp(
                                                                r'[^\u0D80-\u0DFF]'),
                                                            '')
                                                        .trim();
                                                    TtsHelper.speak(cleanName);
                                                  },
                                            child: AnimatedScale(
                                              scale: isSelected ? 1.25 : 1.0,
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              child: Opacity(
                                                opacity: isUsed ? 0.35 : 1.0,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 8),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? color.withValues(
                                                            alpha: 0.2)
                                                        : (isUsed
                                                            ? Colors
                                                                .grey.shade200
                                                            : Colors.white),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? color
                                                          : Colors
                                                              .grey.shade300,
                                                      width: 2.5,
                                                    ),
                                                    boxShadow: isSelected
                                                        ? [
                                                            BoxShadow(
                                                                color: color
                                                                    .withValues(
                                                                        alpha:
                                                                            0.25),
                                                                blurRadius: 5,
                                                                offset:
                                                                    const Offset(
                                                                        0, 2))
                                                          ]
                                                        : [
                                                            const BoxShadow(
                                                                color: Colors
                                                                    .black12,
                                                                blurRadius: 2,
                                                                offset: Offset(
                                                                    0, 1))
                                                          ],
                                                  ),
                                                  child: Container(
                                                    width: 32,
                                                    height: 32,
                                                    decoration: BoxDecoration(
                                                      color: isUsed
                                                          ? Colors.grey
                                                          : color,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          _buildPaintBucket(
                                              id: 'blue',
                                              color: const Color(0xFF1E88E5)),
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

class RoomInteriorPainter extends CustomPainter {
  final bool showSofa;

  RoomInteriorPainter({this.showSofa = true});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Back Wall
    final wallPaint = Paint()..color = const Color(0xFFFFF9C4); // Pale yellow
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.65), wallPaint);

    // 2. Floor
    final floorPaint = Paint()..color = const Color(0xFFD7CCC8); // Wooden brown
    canvas.drawRect(Rect.fromLTWH(0, h * 0.65, w, h * 0.35), floorPaint);

    // 3. Baseboard
    final baseboardPaint = Paint()..color = const Color(0xFF8D6E63);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.65 - 10, w, 10), baseboardPaint);

    // Floor lines for perspective (wooden planks)
    final linePaint = Paint()
      ..color = const Color(0xFFA1887F).withValues(alpha: 0.5)
      ..strokeWidth = 2;
    for (int i = 1; i < 6; i++) {
      double startX = (w / 6) * i;
      double endX = (w / 4) * i - (w / 8);
      canvas.drawLine(Offset(startX, h * 0.65), Offset(endX, h), linePaint);
    }

    // 4. Window
    final windowRect = Rect.fromLTWH(w * 0.15, h * 0.1, w * 0.3, h * 0.35);
    final windowFramePaint = Paint()..color = Colors.white;
    canvas.drawRect(windowRect, windowFramePaint);

    final glassPaint = Paint()..color = const Color(0xFF81D4FA);
    canvas.drawRect(windowRect.deflate(6), glassPaint);

    // Window panes
    final paneStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawLine(Offset(windowRect.left, windowRect.center.dy),
        Offset(windowRect.right, windowRect.center.dy), paneStroke);
    canvas.drawLine(Offset(windowRect.center.dx, windowRect.top),
        Offset(windowRect.center.dx, windowRect.bottom), paneStroke);

    // Curtains
    final curtainPaint = Paint()
      ..color = const Color(0xFFF06292); // Pink curtains
    canvas.drawRect(
        Rect.fromLTWH(w * 0.1, h * 0.08, w * 0.1, h * 0.4), curtainPaint);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.4, h * 0.08, w * 0.1, h * 0.4), curtainPaint);
    final curtainTop = Paint()..color = const Color(0xFFD81B60);
    canvas.drawRect(Rect.fromLTWH(w * 0.1, h * 0.08, w * 0.4, 15), curtainTop);

    // 5. Sofa
    if (showSofa) {
      final sofaColor = const Color(0xFF4DB6AC);
      final sofaPaint = Paint()..color = sofaColor;
      final sofaDark = Paint()..color = const Color(0xFF009688);

      // Sofa back
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.5, h * 0.35, w * 0.45, h * 0.25),
              const Radius.circular(16)),
          sofaDark);

      // Sofa seat
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.45, h * 0.55, w * 0.55, h * 0.12),
              const Radius.circular(12)),
          sofaPaint);

      // Sofa arms
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.45, h * 0.45, 30, h * 0.2),
              const Radius.circular(12)),
          sofaDark);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.95 - 15, h * 0.45, 30, h * 0.2),
              const Radius.circular(12)),
          sofaDark);
    }

    // 6. Mat on the floor
    final matPaint = Paint()..color = const Color(0xFFFFB74D);
    final matPath = Path()
      ..moveTo(w * 0.2, h * 0.75)
      ..lineTo(w * 0.8, h * 0.75)
      ..lineTo(w * 0.9, h * 0.9)
      ..lineTo(w * 0.1, h * 0.9)
      ..close();
    canvas.drawPath(matPath, matPaint);

    final matBorder = Paint()
      ..color = const Color(0xFFF57C00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(matPath, matBorder);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DiningTablePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final legPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.fill;

    // Legs
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.08, h * 0.7),
            const Radius.circular(4)),
        legPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.82, h * 0.3, w * 0.08, h * 0.7),
            const Radius.circular(4)),
        legPaint);

    // Inner legs for depth
    final darkLeg = Paint()..color = const Color(0xFF3E2723);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.2, h * 0.25, w * 0.06, h * 0.6),
            const Radius.circular(2)),
        darkLeg);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.74, h * 0.25, w * 0.06, h * 0.6),
            const Radius.circular(2)),
        darkLeg);

    // Table top
    final topPaint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..style = PaintingStyle.fill;
    final topBorder = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final topRect = Rect.fromLTWH(0, 0, w, h * 0.35);
    final topRRect =
        RRect.fromRectAndRadius(topRect, const Radius.circular(12));

    // Shadow under table top
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, h * 0.1, w, h * 0.35), const Radius.circular(12)),
        Paint()..color = Colors.black26);

    canvas.drawRRect(topRRect, topPaint);
    canvas.drawRRect(topRRect, topBorder);

    // Table runner (cloth)
    final clothPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawRect(Rect.fromLTWH(w * 0.35, 0, w * 0.3, h * 0.4), clothPaint);
    // Cloth pattern
    final patternPaint = Paint()
      ..color = Colors.red.shade300
      ..strokeWidth = 2;
    canvas.drawLine(
        Offset(w * 0.35, h * 0.35), Offset(w * 0.65, h * 0.35), patternPaint);
    canvas.drawLine(
        Offset(w * 0.35, h * 0.38), Offset(w * 0.65, h * 0.38), patternPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BeautifulVasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final baseColor = const Color(0xFF0288D1); // Nice blue vase
    final vasePaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFF01579B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(w * 0.45, 0)
      ..lineTo(w * 0.55, 0) // top rim narrower
      ..quadraticBezierTo(w * 0.53, h * 0.2, w * 0.55, h * 0.3) // neck
      ..quadraticBezierTo(
          w * 0.85, h * 0.6, w * 0.65, h) // right belly narrower
      ..lineTo(w * 0.35, h) // bottom
      ..quadraticBezierTo(w * 0.15, h * 0.6, w * 0.45, h * 0.3) // left belly
      ..quadraticBezierTo(w * 0.47, h * 0.2, w * 0.45, 0) // neck back to top
      ..close();

    // Shadow
    canvas.drawPath(
        path.shift(const Offset(2, 3)), Paint()..color = Colors.black26);

    canvas.drawPath(path, vasePaint);
    canvas.drawPath(path, borderPaint);

    // Decorations
    final decoPaint = Paint()
      ..color = Colors.yellow.shade600
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final decoPath1 = Path()
      ..moveTo(w * 0.2, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.6, w * 0.8, h * 0.5);
    final decoPath2 = Path()
      ..moveTo(w * 0.25, h * 0.7)
      ..quadraticBezierTo(w * 0.5, h * 0.8, w * 0.75, h * 0.7);

    canvas.drawPath(decoPath1, decoPaint);
    canvas.drawPath(decoPath2, decoPaint);

    // Top hole
    final holeRect = Rect.fromLTWH(w * 0.3, 0, w * 0.4, h * 0.1);
    canvas.drawOval(holeRect, Paint()..color = const Color(0xFF01579B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
