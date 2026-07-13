import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../models/shape_types.dart';
import '../widgets/completion_popup.dart';
import '../widgets/draggable_shape_piece.dart';
import '../widgets/game_sounds.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/next_arrow_button.dart';
import '../widgets/shape_drop_outline.dart';
import 'shape_hunt_scene.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_dub.dart';
import '../widgets/math_theme.dart';
import '../../../core/widgets/tap_hint_arrow.dart';

const Color _kThemeColor = Color(0xFF7E57C2);

const _kOutlineLabels = {
  ShapeType.triangle: LocalizedText('සරුංගල් වහල', ta: 'கூடார மேற்கூரை', en: 'Tent roof'),
  ShapeType.rectangle: LocalizedText('සරුංගල් පාදම', ta: 'கூடார அடிப்பகுதி', en: 'Tent base'),
  ShapeType.circle: LocalizedText('රෝදය', ta: 'சக்கரம்', en: 'Wheel'),
  ShapeType.square: LocalizedText('සෙල්ලම් කුට්ටිය', ta: 'விளையாட்டு குடிசை', en: 'Play hut'),
};

const _kInstructionText = LocalizedText(
  'හැඩ හරි තැනට දාලා ක්‍රීඩා පිටිය හදමු.',
  ta: 'வடிவங்களை சரியான இடத்தில் வைத்து விளையாட்டு மைதானம் உருவாக்குவோம்.',
  en: 'Put shapes in the right place to build the playground.',
);
const _kCorrectText = LocalizedText(
  'හොඳයි! දිගටම හදමු.',
  ta: 'நன்று! தொடர்ந்து உருவாக்குவோம்.',
  en: 'Good! Keep building.',
);
const _kCompletedText = LocalizedText(
  'හරිම හොඳයි! ඔයා හැඩ වලින් ලස්සන ක්‍රීඩා පිටියක් හැදුවා.',
  ta: 'மிகவும் நன்று! வடிவங்களால் அழகான விளையாட்டு மைதானம் உருவாக்கினீர்கள்.',
  en: 'Very good! You built a beautiful playground with shapes.',
);
const _kWrongText = LocalizedText(
  'එකම හැඩය තියෙන තැනට දාමු.',
  ta: 'அதே வடிவம் உள்ள இடத்தில் வையுங்கள்.',
  en: 'Put in the place with the same shape.',
);
const _kHeaderTitle = LocalizedText(
  '🛝 ක්‍රීඩා පිටිය හදමු',
  ta: '🛝 விளையாட்டு மைதானம் உருவாக்குவோம்',
  en: '🛝 Build Playground',
);

const _kOutlineOrder = [
  ShapeType.triangle,
  ShapeType.rectangle,
  ShapeType.circle,
  ShapeType.square,
];

class BuildPlaygroundShapesScene extends StatefulWidget {
  const BuildPlaygroundShapesScene({super.key});

  @override
  State<BuildPlaygroundShapesScene> createState() =>
      _BuildPlaygroundShapesSceneState();
}

class _BuildPlaygroundShapesSceneState extends State<BuildPlaygroundShapesScene>
    with TickerProviderStateMixin {
  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  final Set<ShapeType> _placed = {};
  final GlobalKey _firstPieceKey = GlobalKey();
  final GlobalKey _firstOutlineKey = GlobalKey();
  late final BuildPlaygroundShapesAttempt _attempt;

  late final AnimationController _successCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<Offset> _entranceSlide;
  late final Animation<double> _entranceFade;

  bool _completed = false;
  
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';

  @override
  void initState() {
    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    super.initState();
    _attempt = BuildPlaygroundShapesAttempt(
      activityId: 'NUM_45_BUILD_PLAYGROUND_SHAPES_001',
      ageBand: '4-5',
      zone: 'shape_house_plus',
      concept: 'shape_matching',
      shapesTotal: ShapeType.values.length,
    );
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeIn),
    );
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  void _onShapeAccepted(ShapeType type) {
    _attempt.recordDrop(true);
    GameSounds.correct();
    setState(() {
      _placed.add(type);
      _subtitle = _kCorrectText.current;
    });
    if (_placed.length == ShapeType.values.length) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() {
          _completed = true;
          _subtitle = _kCompletedText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
        });
        _successCtrl.forward(from: 0);
        _autoShowCompletion();
      });
    }
  }

  void _showCompletionPopup() {
    
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        _goToNextSubLevel();
      },
    );
  }

  void _onReplay() {
      _introVoiceEnded = false;
      _voiceStarted = false;
    Navigator.of(context).pop();
    setState(() {
      _placed.clear();
      _completed = false;
      
      _attempt.correctDrops = 0;
      _attempt.wrongDrops = 0;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _entranceCtrl.value = 0;
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  void _onDragCanceled() {
    if (_completed) return;
    _attempt.recordDrop(false);
    GameSounds.wrong();
    setState(() {
      _subtitle = _kWrongText.current;
      _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
  }

  void _goToNextSubLevel() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ShapeHuntScene()),
    );
  }

  @override
  
  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _autoShowCompletion() async {
    await Future.delayed(const Duration(milliseconds: 150));
    while (MathDub.isSpeaking.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _showCompletionPopup();
    }
  }
Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg3.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(ignoring: voiceActive, child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double h = constraints.maxHeight;
                  final double mascotH = (h * 0.16).clamp(72.0, 110.0);
                  final double piecesH = (h * 0.16).clamp(70.0, 100.0);
                  final double outlineSize =
                      (constraints.maxWidth * 0.21).clamp(78.0, 118.0);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 4),
                      MathHeaderBar(isDisabled: voiceActive || _completed,
                        title: _kHeaderTitle.current,
                        accentColor: _kThemeColor,
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: mascotH,
                        child: MascotGuide(
                            text: _subtitle, imageAsset: _mascotAsset),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Center(
                          child: mathGlassCard(
                            borderColor: _kThemeColor,
                            padding: const EdgeInsets.symmetric(
                                vertical: 20, horizontal: 12),
                            onReplayVoice: () => MathDub.catShapeQuiz(),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 18,
                              runSpacing: 18,
                              children: _kOutlineOrder.asMap().entries.map((entry) {
                                final i = entry.key;
                                final type = entry.value;
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ShapeDropOutline(
                                      key: i == 0 ? _firstOutlineKey : null,
                                      shapeType: type,
                                      isMatched: _placed.contains(type),
                                      size: outlineSize,
                                      onAccept: () => _onShapeAccepted(type),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _kOutlineLabels[type]!.current,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                              color: Colors.black54,
                                              blurRadius: 4)
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (!_completed)
                        SizedBox(
                          height: piecesH,
                          child: ClipRect(
                            child: SlideTransition(
                              position: _entranceSlide,
                              child: FadeTransition(
                                opacity: _entranceFade,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: mathCardDecoration(radius: 24),
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 16,
                                    runSpacing: 8,
                                    children: ShapeType.values
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      final i = entry.key;
                                      final t = entry.value;
                                      return DraggableShapePiece(
                                        key: i == 0 ? _firstPieceKey : ValueKey(t),
                                        type: t,
                                        isPlaced: _placed.contains(t),
                                        onDragCanceled: _onDragCanceled,
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                  );
                },
              ),
            )),
            
            DragPathHint(
              fromKey: _firstPieceKey,
              toKey: _firstOutlineKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  _placed.isEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
