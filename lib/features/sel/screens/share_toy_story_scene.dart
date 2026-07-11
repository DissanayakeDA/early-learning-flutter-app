import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_dub.dart';
import 'kavi_choice_question_scene.dart';
import '../../../core/assets/app_assets.dart';

class ShareToyStoryScene extends StatefulWidget {
  const ShareToyStoryScene({super.key});
  @override
  State<ShareToyStoryScene> createState() => _ShareToyStorySceneState();
}

class _ShareToyStorySceneState extends State<ShareToyStoryScene> with TickerProviderStateMixin {
  static const _happy = LocalizedText('සතුටුයි', ta: 'மகிழ்ச்சி', en: 'Happy');
  static const _sad = LocalizedText('දුකයි', ta: 'வருத்தம்', en: 'Sad');
  static const _angry = LocalizedText('තරහයි', ta: 'கோபம்', en: 'Angry');

  late final SelAttempt _attempt;
  String? _selectedAnswer;
  bool _isCorrect = false;
  bool _wrongFlash = false;
  String _guideText = const LocalizedText('කවි රතු කාර් එකෙන් සෙල්ලම් කරනවා. අමාලිටත් ඒකෙන් සෙල්ලම් කරන්න ඕනේ.', ta: 'கவி சிவப்பு காரில் விளையாடுகிறான். அமாலிக்கும் அதில் விளையாட வேண்டும்.', en: 'Kavi is playing with the red car. Amali also wants to play with it.').current;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer;
  bool _quizSpeaking = false;
  bool _narrationActive = false;
  int _phase = 0;

  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';

  @override
  void initState() {
    super.initState();
    SelDub.isSpeaking.addListener(_onSelSpeakingChanged);
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    _attempt = SelAttempt(activityId: 'SEL_SHARE_TOY_001', ageBand: '3-5', concepts: ['emotion_recognition', 'sharing', 'turn_taking']);
    _sparkleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _runSequence();
  }

  Future<void> _runSequence() async {
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('Kavi is playing with the red car. Amali also wants to play with it.');
    } else if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/initial.mp3');
    } else {
      await SelDub.playFileAndWait('feelings.mp3');
    }
    if (!mounted) return;
    setState(() => _phase = 1);

    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    setState(() {
      _phase = 2;
      _guideText = const LocalizedText('අමාලිට කොහොම දැනෙනවාද?', ta: 'அமாலிக்கு எப்படி உணர்கிறாள்?', en: 'How does Amali feel?').current;
    });

    setState(() {
      _quizSpeaking = true;
      _narrationActive = true;
    });
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('How does Amali feel?');
    } else if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/how_amali_feels.mp3');
    } else {
      await SelDub.playFileAndWait('feelings-quiz1.mp3');
    }
    if (mounted) setState(() => _quizSpeaking = false);

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _phase = 3);

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted || _isCorrect) {
      if (mounted) setState(() => _narrationActive = false);
      return;
    }
    await _voiceAnswers();
    if (mounted) setState(() => _narrationActive = false);
  }

  Future<void> _voiceAnswers() async {
    if (_isEnglish) {
      final answers = [(_happy.current, 'Happy'), (_sad.current, 'Sad'), (_angry.current, 'Angry')];
      for (final pair in answers) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = pair.$1);
        await SelDub.englishSpeakAndWait(pair.$2);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _voicedAnswer = null);
      }
    } else if (_isTamil) {
      SelDub.playTamilFeeling('happy-face-answ.mp3');
      final keys = [_happy.current, _sad.current, _angry.current];
      for (final key in keys) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = key);
        await Future.delayed(const Duration(milliseconds: 2000));
        if (mounted) setState(() => _voicedAnswer = null);
        await Future.delayed(const Duration(milliseconds: 200));
      }
    } else {
      SelDub.playFile('happy-face-ans.mp3');
      final keys = [_happy.current, _sad.current, _angry.current];
      for (final key in keys) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = key);
        await Future.delayed(const Duration(milliseconds: 2000));
        if (mounted) setState(() => _voicedAnswer = null);
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
  }

  Future<void> _replayQuizVoice() async {
    setState(() {
      _quizSpeaking = true;
      _narrationActive = true;
    });
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('How does Amali feel?');
    } else if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/how_amali_feels.mp3');
    } else {
      await SelDub.playFileAndWait('feelings-quiz1.mp3');
    }
    if (mounted) setState(() => _quizSpeaking = false);
    if (!mounted || _isCorrect) {
      if (mounted) setState(() => _narrationActive = false);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 400));
    await _voiceAnswers();
    if (mounted) setState(() => _narrationActive = false);
  }

  void _onSelSpeakingChanged() {
    if (mounted) setState(() {});
  }


  @override
  void dispose() {
    SelDub.isSpeaking.removeListener(_onSelSpeakingChanged);
    SelDub.stopAll();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect || _phase < 3) return;
    setState(() {
      _selectedAnswer = answer;
      _voicedAnswer = null;
      if (answer == _sad.current) {
        _isCorrect = true;
        _wrongFlash = false;
        _guideText = const LocalizedText('හරිම හොඳයි! අමාලිට දුකයි.', ta: 'மிகவும் நன்று! அமாலிக்கு வருத்தம்.', en: 'Very good! Amali is sad.').current;
        _attempt.recordEmotionAttempt('sad', true);
        _sparkleCtrl.forward(from: 0);
        _playEndVoiceThenAdvance();
      } else {
        _wrongFlash = true;
        _guideText = const LocalizedText('තව වරක් බලමු. අමාලිගේ මුහුණ බලන්න.', ta: 'மீண்டும் பாருங்கள். அமாலியின் முகத்தைப் பாருங்கள்.', en: "Let's look again. Look at Amali's face.").current;
        _attempt.recordEmotionAttempt(answer == _happy.current ? 'happy' : 'angry', false);
        if (_isEnglish) {
          SelDub.englishSpeak("Let's look again. Look at Amali's face.");
        } else {
          SelDub.oneMoreTime();
        }
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted && !_isCorrect) setState(() { _selectedAnswer = null; _wrongFlash = false; });
        });
      }
    });
  }

  /// Plays the correct-answer end voice, then auto-advances to the next
  /// scene 0.5 seconds after it finishes — no manual "next" tap required.
  Future<void> _playEndVoiceThenAdvance() async {
    if (_isEnglish) {
      await SelDub.englishSpeakAndWait('Very good! Amali is sad.');
    } else if (_isTamil) {
      await SelDub.tamilVeryGood();
    } else {
      await SelDub.playFileAndWait('feelings-q1ans.mp3');
    }
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    _goToNext();
  }

  void _goToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => KaviChoiceQuestionScene(attempt: _attempt)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1.0, end: _phase == 0 ? 1.0 : 1.5),
            duration: const Duration(milliseconds: 2500),
            curve: Curves.easeInOut,
            builder: (context, scale, child) => Transform.scale(scale: scale, alignment: const Alignment(0.6, 0.0), child: child),
            child: AppAssets.svg('assets/images/math-func/scene1.svg', fit: BoxFit.cover),
          ),
        ),
        AnimatedOpacity(
          opacity: _phase >= 2 ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 500),
          child: Positioned.fill(
            child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: 0.6), Colors.black.withValues(alpha: 0.9)]))),
          ),
        ),
        SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 16),
            Row(children: [
              const SizedBox(width: 16),
              if (_phase == 3 && !_isCorrect) GestureDetector(
                onTap: _replayQuizVoice,
                child: SizedBox(width: 68, height: 68, child: _quizSpeaking
                    ? AppAssets.lottie('assets/images/math-func/basic/speaking.json', fit: BoxFit.contain)
                    : Container(margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22))),
              ),
              AnimatedOpacity(
                opacity: _phase == 2 ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 400),
                child: MascotGuide(text: _guideText, imageAsset: null),
              ),
              const SizedBox(width: 16),
            ]),
            const SizedBox(height: 16),
            Expanded(
              flex: 2,
              child: AnimatedOpacity(
                opacity: _phase >= 2 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Center(child: AspectRatio(aspectRatio: 16 / 9, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)), clipBehavior: Clip.antiAlias, child: AppAssets.svg('assets/images/math-func/question1.svg', fit: BoxFit.cover)))),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 3,
              child: AnimatedOpacity(
                opacity: _phase == 3 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: IgnorePointer(
                    ignoring: _narrationActive || SelDub.isSpeaking.value,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _buildEmojiCard(_happy.current, '\u{1F604}', false),
                      const SizedBox(width: 24),
                      _buildEmojiCard(_sad.current, '\u{1F622}', true),
                      const SizedBox(width: 24),
                      _buildEmojiCard(_angry.current, '\u{1F620}', false),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildEmojiCard(String answer, String emoji, bool isCorrectAnswer) {
    final isVoiced = _voicedAnswer == answer;
    final isSelected = _selectedAnswer == answer;
    final isCorrectSelected = _isCorrect && isSelected && isCorrectAnswer;
    final isWrongSelected = _wrongFlash && isSelected;
    final Color? borderColor = isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : null;
    final Color glowColor = isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : Colors.amber;

    return AnimatedScale(
      scale: isVoiced ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        if (isVoiced || isSelected)
          Positioned.fill(child: AnimatedContainer(duration: const Duration(milliseconds: 200), decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: glowColor.withValues(alpha: 0.7), blurRadius: 24, spreadRadius: 6)]))),
        PhotoAnswerCard(
          imageAsset: null,
          label: '$answer $emoji',
          isSelected: isSelected || isVoiced,
          onTap: () => _onAnswerSelected(answer),
          borderColor: borderColor,
        ),
        if (isCorrectSelected)
          AnimatedBuilder(
            animation: _sparkleCtrl,
            builder: (context, child) => Positioned(
              top: -40 * (1 - _sparkleCtrl.value),
              child: Opacity(opacity: 1 - _sparkleCtrl.value, child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80)),
            ),
          ),
      ]),
    );
  }
}
