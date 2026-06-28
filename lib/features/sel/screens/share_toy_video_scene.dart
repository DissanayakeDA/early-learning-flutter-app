import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_completion.dart';
import '../widgets/sel_dub.dart';

class ShareToyVideoScene extends StatefulWidget {
  const ShareToyVideoScene({super.key});

  @override
  State<ShareToyVideoScene> createState() => _ShareToyVideoSceneState();
}

class _ShareToyVideoSceneState extends State<ShareToyVideoScene>
    with TickerProviderStateMixin {
  bool get _isTamil => AppLanguageScope.code == 'ta';
  bool get _isEnglish => AppLanguageScope.code == 'en';
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;
  String? _selectedAnswer;
  bool _isCorrect = false;
  String _guideText = const LocalizedText('සතුටු මුහුණ කොයිකද? තෝරන්න.', ta: 'மகிழ்ச்சியான முகம் எது? தேர்ந்தெடுங்கள்.', en: 'Which is the happy face? Choose.').current;
  late final AnimationController _sparkleCtrl;
  String? _voicedAnswer;

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _controller =
        VideoPlayerController.asset('assets/images/math-func/feelings.mp4')
          ..initialize().then((_) {
            // Ensure the first frame is shown after the video is initialized
            setState(() {});
            _controller.play();
          });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    if (_controller.value.position == _controller.value.duration &&
        _controller.value.duration > Duration.zero) {
      if (!_isVideoCompleted) {
        setState(() {
          _isVideoCompleted = true;
        });
        _playQuizThenAns();
      }
    }
  }

  Future<void> _playQuizThenAns() async {
    if (_isTamil) {
      SelDub.playTamilFeeling('select happy face.mp3');
    } else if (_isEnglish) {
      await SelDub.englishSpeakAndWait('Which is the happy face? Choose.');
      if (!mounted || _isCorrect) return;
      final answers = [
        ('happy', 'Happy'),
        ('sad', 'Sad'),
        ('angry', 'Angry'),
        ('scared', 'Scared'),
      ];
      for (final pair in answers) {
        if (!mounted || _isCorrect) break;
        setState(() => _voicedAnswer = pair.$1);
        await SelDub.englishSpeakAndWait(pair.$2);
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() => _voicedAnswer = null);
      }
    } else {
      await SelDub.playFileAndWait('happy-face.wav');
    }
  }

  void _togglePause() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    _sparkleCtrl.dispose();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _onAnswerSelected(String answer) {
    if (_isCorrect) return;

    SelDub.ansLoopStop();
    setState(() {
      _selectedAnswer = answer;
      _voicedAnswer = null;
      if (answer == 'happy') {
        _isCorrect = true;
        _guideText = const LocalizedText('හරිම හොඳයි! මේක තමයි සතුටු මුහුණ.', ta: 'மிகவும் நன்று! இதுதான் மகிழ்ச்சியான முகம்.', en: 'Very good! This is the happy face.').current;
        _sparkleCtrl.forward(from: 0);
        if (_isTamil) {
          SelDub.tamilVeryGood();
        } else if (_isEnglish) {
          SelDub.englishSpeak('Very good!');
        } else {
          SelDub.playFile('happy-face-ans.wav');
        }
      } else {
        _guideText = const LocalizedText('තව වරක් බලමු. සතුටු මුහුණ කොයිකද?', ta: 'மீண்டும் பாருங்கள். மகிழ்ச்சியான முகம் எது?', en: "Let's look again. Which is the happy face?").current;
        SelDub.oneMoreTime();
      }
    });
  }

  Future<void> _replay() async {
    SelDub.ansLoopStop();
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
      _voicedAnswer = null;
      _guideText = const LocalizedText('සතුටු මුහුණ කොයිකද? තෝරන්න.', ta: 'மகிழ்ச்சியான முகம் எது? தேர்ந்தெடுங்கள்.', en: 'Which is the happy face? Choose.').current;
      _sparkleCtrl.reset();
    });
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  /// When the child opened this scene — reported as time spent to the parent
  /// progress dashboard on completion.
  final DateTime _startedAt = DateTime.now();

  void _finish() {
    awardSelHeartPoints(
      context,
      activityId: 'share-toy',
      onBackToHome: () => backToFeelingsHome(context),
      durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full Screen Video Player
          if (_controller.value.isInitialized)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          else
            const Positioned.fill(
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),

          // Back button
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => backToFeelingsHome(context),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 28),
                ),
              ),
            ),
          ),

          // Question overlay after video ends
          if (_isVideoCompleted)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.85),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_isEnglish) SelDub.englishSpeak('Which is the happy face? Choose.');
                              else SelDub.playFile('happy-face.wav');
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22),
                            ),
                          ),
                          MascotGuide(
                            text: _guideText,
                            imageAsset: null,
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 32,
                            runSpacing: 24,
                            children: [
                              _buildAnswerCard('happy', 'assets/images/math-func/happy.jpg',
                                  const LocalizedText('සතුටුයි', ta: 'மகிழ்ச்சி', en: 'Happy').current,
                                  () { if (_isEnglish) SelDub.englishSpeak('Happy'); }),
                              _buildAnswerCard('sad', 'assets/images/math-func/sad.jpg',
                                  const LocalizedText('දුකයි', ta: 'வருத்தம்', en: 'Sad').current,
                                  () { if (_isEnglish) SelDub.englishSpeak('Sad'); }),
                              _buildAnswerCard('angry', 'assets/images/math-func/angry.jpg',
                                  const LocalizedText('තරහයි', ta: 'கோபம்', en: 'Angry').current,
                                  () { if (_isEnglish) SelDub.englishSpeak('Angry'); }),
                              _buildAnswerCard('scared', 'assets/images/math-func/scared.jpg',
                                  const LocalizedText('බයයි', ta: 'பயம்', en: 'Scared').current,
                                  () { if (_isEnglish) SelDub.englishSpeak('Scared'); }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Pause, Replay & Next Buttons
          Positioned(
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_isVideoCompleted) ...[
                  GestureDetector(
                    onTap: _togglePause,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.deepPurple,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                GestureDetector(
                  onTap: _replay,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.replay_rounded,
                      color: Colors.orange,
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                if (_isVideoCompleted && _isCorrect)
                  SharedNextButton(
                    size: 68,
                    onPressed: _finish,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard(String key, String imageAsset, String label, VoidCallback onReplay) {
    final isVoiced = _voicedAnswer == key;
    final isSelected = _selectedAnswer == key;
    final isCorrectSelected = _isCorrect && isSelected;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (isVoiced)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.7), blurRadius: 24, spreadRadius: 6)],
              ),
            ),
          ),
        PhotoAnswerCard(
          imageAsset: imageAsset,
          label: label,
          isSelected: isSelected || isVoiced,
          onTap: () => _onAnswerSelected(key),
          showLabel: isSelected || isVoiced,
        ),
        if (isCorrectSelected)
          AnimatedBuilder(
            animation: _sparkleCtrl,
            builder: (context, child) => Positioned(
              top: -40 * (1 - _sparkleCtrl.value),
              child: Opacity(
                opacity: 1 - _sparkleCtrl.value,
                child: const Icon(Icons.star_rounded, color: Colors.amber, size: 80),
              ),
            ),
          ),
        Positioned(
          left: -16,
          top: 10,
          child: GestureDetector(
            onTap: onReplay,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isVoiced ? Colors.amber : Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6)],
              ),
              child: Icon(Icons.volume_up_rounded, size: 16, color: isVoiced ? Colors.white : Colors.deepPurple),
            ),
          ),
        ),
      ],
    );
  }
}
