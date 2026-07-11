import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import '../models/activity_attempt.dart';
import '../widgets/completion_popup.dart';
import '../widgets/game_sounds.dart';
import '../widgets/math_dub.dart';
import '../widgets/mascot_guide.dart';
import '../widgets/game_motion.dart';
import '../widgets/next_arrow_button.dart';
import '../../../core/widgets/tap_hint_arrow.dart';
import '../widgets/math_header_bar.dart';
import '../widgets/math_theme.dart';
import '../../../core/assets/app_assets.dart';

const Color _kThemeColor = Color(0xFF4DB6AC);

const _kInstructionText = LocalizedText(
  'දේවල් තෝරලා ඔයාගේම රටාවක් හදමු.',
  ta: 'பொருட்களைத் தேர்ந்தெடுத்து உங்கள் சொந்த வடிவமைப்பை உருவாக்குவோம்.',
  en: 'Choose items and create your own pattern.',
);
const _kCompletedText = LocalizedText(
  'හරිම හොඳයි! ඔයා ලස්සන රටාවක් හැදුවා.',
  ta: 'மிகவும் நன்று! அழகான வடிவமைப்பை உருவாக்கினீர்கள்.',
  en: 'Very good! You created a beautiful pattern.',
);
const _kWrongPatternText = LocalizedText(
  'මේක රටාවක් නෙවෙයි. එකක් ඇර එකක් තියමු.',
  ta: 'இது வடிவமைப்பு அல்ல. ஒன்று விட்டு ஒன்று வையுங்கள்.',
  en: "That's not a pattern. Place one after another.",
);
const _kPartialText = LocalizedText(
  'ඉතුරු තැන්වලටත් දේවල් දාමු.',
  ta: 'மீதமுள்ள இடங்களிலும் பொருட்களை வையுங்கள்.',
  en: 'Put items in the remaining places too.',
);
const _kHeaderTitle = LocalizedText(
  '🎨 රටාව හදමු',
  ta: '🎨 வடிவமைப்பை உருவாக்குவோம்',
  en: '🎨 Create Pattern',
);

class PatternCreateScene extends StatefulWidget {
  const PatternCreateScene({super.key});

  @override
  State<PatternCreateScene> createState() => _PatternCreateSceneState();
}

class _PatternCreateSceneState extends State<PatternCreateScene>
    with TickerProviderStateMixin {
  late final PatternCreateAttempt _attempt;
  late final AnimationController _successCtrl;
  late final AnimationController _sparkleCtrl;

  bool _completed = false;
  String _subtitle = _kInstructionText.current;
  String _mascotAsset = 'assets/images/math-func/bunny.png';
  bool _showSparkle = false;
  int _mistakes = 0;
  final GlobalKey _firstSourceKey = GlobalKey();
  final GlobalKey _firstSlotKey = GlobalKey();

  final String _mangoPath = 'assets/images/math-func/mango.png';
  final String _bananaPath = 'assets/images/math-func/banana.png';

  final List<String?> _slots = [null, null, null, null];

  bool _introVoiceEnded = false;
  bool _voiceStarted = false;

  @override
  void initState() {
    super.initState();
    _attempt = PatternCreateAttempt(
      activityId: 'NUM_45_PATTERN_CREATE_001',
      ageBand: '4-5',
      zone: 'pattern_path',
      concept: 'pattern_create',
    );
    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    MathDub.isQuizSpeaking.addListener(_onVoiceStateChanged);
    _playIntroThenQuiz();
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    if (MathDub.isQuizSpeaking.value) {
      _voiceStarted = true;
    } else if (_voiceStarted) {
      _introVoiceEnded = true;
    }
    setState(() {});
  }

  void _playIntroThenQuiz() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) MathDub.patternCreateQuiz();
    });
  }

  @override
  void dispose() {
    MathDub.isQuizSpeaking.removeListener(_onVoiceStateChanged);
    _successCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAccept(int index, String data) {
    if (_completed) return;

    bool isWrong = false;
    if (index > 0 && _slots[index - 1] == data) isWrong = true;
    if (index < 3 && _slots[index + 1] == data) isWrong = true;

    if (isWrong) {
      _mistakes++;
      GameSounds.wrong();
      setState(() {
        _subtitle = _kWrongPatternText.current;
        _mascotAsset = 'assets/images/math-func/bunny-sad.png';
      });
      MathDub.patternCreateWrong();
      return;
    }

    GameSounds.tap();
    setState(() {
      _slots[index] = data;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });

    _checkPattern();
  }

  void _removeSlot(int index) {
    if (_completed) return;
    setState(() {
      _slots[index] = null;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
  }

  void _checkPattern() {
    // If all 4 slots are filled
    if (_slots.every((slot) => slot != null)) {
      // Check if it's an AB pattern
      bool isAB1 = _slots[0] == _mangoPath &&
          _slots[1] == _bananaPath &&
          _slots[2] == _mangoPath &&
          _slots[3] == _bananaPath;
      bool isAB2 = _slots[0] == _bananaPath &&
          _slots[1] == _mangoPath &&
          _slots[2] == _bananaPath &&
          _slots[3] == _mangoPath;

      if (isAB1 || isAB2) {
        _attempt.recordCompletion(_mistakes);
        GameSounds.correct();
        setState(() {
          _completed = true;
          _subtitle = _kCompletedText.current;
          _mascotAsset = 'assets/images/math-func/bunny-smile.png';
          _showSparkle = true;
        });
        _sparkleCtrl.forward(from: 0);
        _successCtrl.forward(from: 0);
        MathDub.patternCreateEnd();

        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) setState(() => _showSparkle = false);
        });
        _autoShowCompletion();
      } else {
        _mistakes++;
        GameSounds.wrong();
        setState(() {
          _subtitle = _kWrongPatternText.current;
          _mascotAsset = 'assets/images/math-func/bunny-sad.png';
        });
        MathDub.patternCreateWrong();
      }
    } else {
      // Not full yet — each slot fill is a correct step
      MathDub.partialCorrect();
      setState(() { _mascotAsset = 'assets/images/math-func/bunny-clap.png'; });
      setState(() {
        _subtitle = _kPartialText.current;
      });
    }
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

  void _showCompletionPopup() {
    CompletionPopup.show(
      context,
      onReplay: _onReplay,
      onNext: () {
        Navigator.of(context).pop();
        Navigator.of(context).pop(true);
      },
    );
  }

  void _onReplay() {
    Navigator.of(context).pop();
    setState(() {
      for (var i = 0; i < _slots.length; i++) {
        _slots[i] = null;
      }
      _completed = false;
      _showSparkle = false;
      _mistakes = 0;
      _introVoiceEnded = false;
      _voiceStarted = false;
      _attempt.attempts = 0;
      _attempt.correctActions = 0;
      _attempt.wrongActions = 0;
      _attempt.status = AttemptStatus.emerging;
      _attempt.completedAt = null;
      _subtitle = _kInstructionText.current;
      _mascotAsset = 'assets/images/math-func/bunny.png';
    });
    _successCtrl.reset();
    _sparkleCtrl.reset();
    _playIntroThenQuiz();
  }

  @override
  Widget build(BuildContext context) {
    final bool voiceActive = !_introVoiceEnded || MathDub.isQuizSpeaking.value;
    return Scaffold(
      body: mathSceneBackground(
        asset: 'assets/images/math-func/bg5.svg',
        tint: _kThemeColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: IgnorePointer(
                ignoring: voiceActive,
                child: Column(
                  children: [
                    const SizedBox(height: 4),
                    MathHeaderBar(
                      title: _kHeaderTitle.current,
                      accentColor: _kThemeColor,
                      isDisabled: voiceActive || _completed,
                    ),
                    const SizedBox(height: 8),
                    MascotGuide(text: _subtitle, imageAsset: _mascotAsset),
                    const Spacer(flex: 2),

                    // Slots Area
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: mathGlassCard(
                        borderColor: _kThemeColor,
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 12),
                        onReplayVoice: () => MathDub.patternCreateQuiz(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                              4,
                              (index) => Flexible(
                                    child: _buildDropSlot(index,
                                        key: index == 0 ? _firstSlotKey : null),
                                  )),
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Draggable Options Area
                    if (!_completed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: mathGlassCard(
                          borderColor: _kThemeColor,
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Flexible(
                                child: _buildDraggableSource(_mangoPath,
                                    key: _firstSourceKey),
                              ),
                              Flexible(child: _buildDraggableSource(_bananaPath)),
                            ],
                          ),
                        ),
                      ),

                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
            DragPathHint(
              fromKey: _firstSourceKey,
              toKey: _firstSlotKey,
              visible: !_completed &&
                  _introVoiceEnded &&
                  !MathDub.isQuizSpeaking.value &&
                  _slots.every((slot) => slot == null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropSlot(int index, {Key? key}) {
    final slotContent = _slots[index];

    return DragTarget<String>(
      key: key,
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return GestureDetector(
          onTap: () =>
              _removeSlot(index), // Tap to remove if they made a mistake
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: slotContent != null
                    ? Colors.transparent
                    : (isHovering ? Colors.orange[100] : Colors.grey[200]),
                border: slotContent != null
                    ? null
                    : Border.all(
                        color: isHovering ? Colors.orange : Colors.grey,
                        width: 2,
                        style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  if (slotContent != null)
                    Image(image: AppAssets.image(slotContent),
                        width: 60, height: 60, fit: BoxFit.contain)
                  else if (!isHovering)
                    const Text('+',
                        style: TextStyle(fontSize: 32, color: Colors.black38)),
                  if (_showSparkle && slotContent != null)
                    AnimatedBuilder(
                      animation: _sparkleCtrl,
                      builder: (context, child) {
                        return Positioned(
                          top: -20 * (1 - _sparkleCtrl.value),
                          child: Opacity(
                            opacity: 1 - _sparkleCtrl.value,
                            child: const Icon(Icons.star_rounded,
                                color: Colors.amber, size: 40),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
      onWillAcceptWithDetails: (details) {
        if (_completed) return false;
        if (_slots[index] != null) return false;
        for (int i = 0; i < index; i++) {
          if (_slots[i] == null) return false;
        }
        return true;
      },
      onAcceptWithDetails: (details) => _onAccept(index, details.data),
    );
  }

  Widget _buildDraggableSource(String assetPath, {Key? key}) {
    final image = Image(
      image: AppAssets.image(assetPath),
      width: 70,
      height: 70,
      fit: BoxFit.contain,
    );

    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: image,
    );

    return Draggable<String>(
      key: key,
      data: assetPath,
      feedback: DragLiftFeedback(scale: 1.2, child: card),
      childWhenDragging: Opacity(opacity: 0.5, child: card),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: HoverFloat(amplitude: 3, child: card),
      ),
    );
  }
}
