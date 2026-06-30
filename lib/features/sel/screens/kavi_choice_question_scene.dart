import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../models/sel_attempt.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_dub.dart';
import 'share_toy_happy_ending_scene.dart';

class KaviChoiceQuestionScene extends StatefulWidget {
  const KaviChoiceQuestionScene({super.key, required this.attempt});
  final SelAttempt attempt;
  @override
  State<KaviChoiceQuestionScene> createState() => _KaviChoiceQuestionSceneState();
}

class _KaviChoiceQuestionSceneState extends State<KaviChoiceQuestionScene> with TickerProviderStateMixin {
  static const _hideCar = LocalizedText('කාර් එක සඟවන්න', ta: 'காரை மறைப்பது', en: 'Hide the car');
  static const _playTogether = LocalizedText('සමගියෙන් සෙල්ලම් කරන්න', ta: 'ஒற்றுமையாக விளையாடுவது', en: 'Play together peacefully');
  static const _shoutAmali = LocalizedText('අමාලිට කෑ ගහන්න', ta: 'அமாலியிடம் கத்துவது', en: 'Shout at Amali');

  String? _selectedAnswer;
  bool _isCorrect = false;
  bool _wrongFlash = false;
  String _guideText = const LocalizedText('කවි මොකක් කරන්න හොඳද?', ta: 'கவி என்ன செய்ய வேண்டும்?', en: 'What should Kavi do?').current;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer;
  bool _quizSpeaking = false;
  int _phase = 0;

  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    _sparkleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _phase = 1);

    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _phase = 2);

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _phase = 3);

    setState(() => _quizSpeaking = true);
    if (_isTamil) {
      await SelDub.playTamilFeelingAndWait('feelings/what_should_kavi_do.mp3');
      if (mounted) setState(() => _quizSpeaking = false);
      if (!mounted) return;
      await _voiceAnswersTamil();
    } else if (_isEnglish) {
      await SelDub.englishSpeakAndWait('What should Kavi do?');
      if (mounted) setState(() => _quizSpeaking = false);
      if (!mounted || _isCorrect) return;
      await _voiceAnswersEnglish();
    } else {
      await SelDub.playFileAndWait('feelings-quiz2.mp3');
      if (mounted) setState(() => _quizSpeaking = false);
      if (!mounted || _isCorrect) return;
      await Future.delayed(const Duration(milliseconds: 600));
      await _voiceAnswersSinhala();
    }
  }

  Future<void> _voiceAnswersEnglish() async {
    final answers = ['Hide the car', 'Play together peacefully', 'Shout at Amali'];
    final keys = [_hideCar.current, _playTogether.current, _shoutAmali.current];
    for (int i = 0; i < answers.length; i++) {
      if (!mounted || _isCorrect) break;
      if (_isTamil && i == 2) break;
      setState(() => _voicedAnswer = keys[i]);
      await SelDub.englishSpeakAndWait(answers[i]);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) setState(() => _voicedAnswer = null);
    }
  }

  Future<void> _voiceAnswersTamil() async {
    final files = ['feelings/hide_car.mp3', 'feelings/play_peace.mp3'];
    final keys = [_hideCar.current, _playTogether.current];
    for (int i = 0; i < files.length; i++) {
      if (!mounted || _isCorrect) break;
      setState(() => _voicedAnswer = keys[i]);
      await SelDub.playTamilFeelingAndWait(files[i]);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) setState(() => _voicedAnswer = null);
    }
  }

  Future<void> _voiceAnswersSinhala() async {
    SelDub.playFileFrom('feelings-ans.mp3', const Duration(milliseconds: 500));
    final keys = [_hideCar.current, _playTogether.current, _shoutAmali.current];
    for (final key in keys) {
      if (!mounted || _isCorrect) break;
      setState(() => _voicedAnswer = key);
      await Future.delayed(const Duration(milliseconds: 3200));
      if (mounted) setState(() => _voicedAnswer = null);
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    SelDub.stopAll();
    _sparkleCtrl.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect || _phase < 3) return;
    setState(() {
      _selectedAnswer = answer;
      _voicedAnswer = null;
      if (answer == _playTogether.current) {
        _isCorrect = true;
        _wrongFlash = false;
        _guideText = const LocalizedText('නියමයි! යාළුවන්ට සමගියෙන් සෙල්ලම් කරන්න පුළුවන්.', ta: 'அருமை! நண்பர்களுடன் ஒற்றுமையாக விளையாடலாம்.', en: 'Great! Friends can play together peacefully.').current;
        widget.attempt.recordChoiceAttempt('share', true);
        _sparkleCtrl.forward(from: 0);
        if (_isEnglish) {
          SelDub.englishSpeak('Great! Friends can play together peacefully.');
        } else if (_isTamil) {
          SelDub.tamilVeryGood();
        } else {
          SelDub.playFile('feelings-end.mp3');
        }
      } else {
        _wrongFlash = true;
        _guideText = const LocalizedText('තව වරක් හිතමු. යාළුවාට කරුණාවෙන් උදව් කරමු.', ta: 'மீண்டும் யோசிப்போம். நண்பனுக்கு அன்பாக உதவுவோம்.', en: "Let's think again. Let's help our friend kindly.").current;
        widget.attempt.recordChoiceAttempt(answer == _hideCar.current ? 'hide' : 'shout', false);
        if (_isEnglish) {
          SelDub.englishSpeak("Let's think again. Let's help our friend kindly.");
        } else {
          SelDub.oneMoreTime();
        }
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted && !_isCorrect) setState(() { _selectedAnswer = null; _wrongFlash = false; });
        });
      }
    });
  }

  Future<void> _replayQuizVoice() async {
    setState(() => _quizSpeaking = true);
    if (_isEnglish) { await SelDub.englishSpeakAndWait('What should Kavi do?'); }
    else if (_isTamil) { await SelDub.playTamilFeelingAndWait('feelings/what_should_kavi_do.mp3'); }
    else { await SelDub.playFileAndWait('feelings-quiz2.mp3'); }
    if (mounted) setState(() => _quizSpeaking = false);
    if (!mounted || _isCorrect) return;
    await Future.delayed(const Duration(milliseconds: 400));
    await _replayAnswerVoices();
  }

  Future<void> _replayAnswerVoices() async {
    if (_isEnglish) { await _voiceAnswersEnglish(); }
    else if (_isTamil) { await _voiceAnswersTamil(); }
    else { await _voiceAnswersSinhala(); }
  }

  void _goToNext() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ShareToyHappyEndingScene(attempt: widget.attempt)),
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
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeInOut,
            builder: (context, scale, child) => Transform.scale(scale: scale, alignment: const Alignment(-0.3, 0.0), child: child),
            child: SvgPicture.asset('assets/images/math-func/scene2.svg', fit: BoxFit.cover),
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
              if (_phase == 3) GestureDetector(onTap: _replayQuizVoice, child: SizedBox(width: 68, height: 68, child: _quizSpeaking ? Lottie.asset('assets/images/math-func/basic/speaking.json', fit: BoxFit.contain) : Container(margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22)))),
              AnimatedOpacity(opacity: _phase == 3 ? 1.0 : 0.0, duration: const Duration(milliseconds: 500), child: MascotGuide(text: _guideText, imageAsset: null)),
              const SizedBox(width: 16),
            ]),
            const SizedBox(height: 16),
            Expanded(
              flex: 2,
              child: AnimatedOpacity(
                opacity: _phase >= 2 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Center(child: AspectRatio(aspectRatio: 16 / 9, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)), clipBehavior: Clip.antiAlias, child: SvgPicture.asset('assets/images/math-func/question2.svg', fit: BoxFit.cover)))),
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
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _buildAnswerCard(_hideCar.current, 'assets/images/math-func/answer1.svg', false),
                    const SizedBox(width: 24),
                    _buildAnswerCard(_playTogether.current, 'assets/images/math-func/answer2.svg', true),
                    if (!_isTamil) ...[
                      const SizedBox(width: 24),
                      _buildAnswerCard(_shoutAmali.current, 'assets/images/math-func/answer3.svg', false),
                    ],
                    const SizedBox(width: 12),
                    if (!_isTamil) GestureDetector(onTap: _replayAnswerVoices, child: Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6)]), child: const Icon(Icons.volume_up_rounded, size: 24, color: Colors.deepPurple))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        if (_isCorrect) Positioned(bottom: 24, right: 24, child: SharedNextButton(onPressed: _goToNext)),
      ]),
    );
  }

  Widget _buildAnswerCard(String key, String imageAsset, bool isCorrectAnswer) {
    final isVoiced = _voicedAnswer == key;
    final isSelected = _selectedAnswer == key;
    final isCorrectSelected = _isCorrect && isSelected && isCorrectAnswer;
    final isWrongSelected = _wrongFlash && isSelected;
    final Color glowColor = isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : Colors.amber;

    return AnimatedScale(
      scale: isVoiced ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        if (isVoiced || isSelected)
          Positioned.fill(child: AnimatedContainer(duration: const Duration(milliseconds: 200), decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: glowColor.withValues(alpha: 0.7), blurRadius: 24, spreadRadius: 6)]))),
        PhotoAnswerCard(
          imageAsset: imageAsset,
          label: key,
          isSelected: isSelected || isVoiced,
          onTap: () => _onAnswerSelected(key),
          borderColor: isCorrectSelected ? Colors.green : isWrongSelected ? Colors.red : null,
        ),
        if (isCorrectSelected)
          AnimatedBuilder(animation: _sparkleCtrl, builder: (context, child) => Positioned(top: -40 * (1 - _sparkleCtrl.value), child: Opacity(opacity: 1 - _sparkleCtrl.value, child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80)))),
      ]),
    );
  }
}
