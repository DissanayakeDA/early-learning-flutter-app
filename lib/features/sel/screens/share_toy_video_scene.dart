import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/mascot_guide.dart';
import '../../numeracy/widgets/shared_next_button.dart';
import '../widgets/photo_answer_card.dart';
import '../widgets/sel_completion.dart';
import '../widgets/sel_dub.dart';
import '../../../core/assets/app_assets.dart';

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

  @override
  void initState() {
    super.initState();
    _sparkleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _controller =
        AppAssets.videoController('assets/images/math-func/feelings.mp4')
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
        if (_isTamil) {
          SelDub.playTamilFeeling('select happy face.mp3');
        } else if (_isEnglish) {
          SelDub.englishSpeak('Which is the happy face? Choose.');
        } else {
          SelDub.playFile('happy-face.wav');
        }
      }
    }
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

    setState(() {
      _selectedAnswer = answer;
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
    setState(() {
      _isVideoCompleted = false;
      _selectedAnswer = null;
      _isCorrect = false;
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
                            spacing: 24,
                            runSpacing: 24,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  PhotoAnswerCard(
                                    imageAsset:
                                        'assets/images/math-func/happy.jpg',
                                    label: const LocalizedText('සතුටුයි', ta: 'மகிழ்ச்சி', en: 'Happy').current,
                                    isSelected: _selectedAnswer == 'happy',
                                    onTap: () => _onAnswerSelected('happy'),
                                    showLabel: _selectedAnswer == 'happy',
                                  ),
                                  if (_isCorrect)
                                    AnimatedBuilder(
                                      animation: _sparkleCtrl,
                                      builder: (context, child) {
                                        return Positioned(
                                          top: -40 * (1 - _sparkleCtrl.value),
                                          child: Opacity(
                                            opacity: 1 - _sparkleCtrl.value,
                                            child: const Icon(
                                                Icons.star_rounded,
                                                color: Colors.amber,
                                                size: 80),
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                              PhotoAnswerCard(
                                imageAsset: 'assets/images/math-func/sad.jpg',
                                label: const LocalizedText('දුකයි', ta: 'வருத்தம்', en: 'Sad').current,
                                isSelected: _selectedAnswer == 'sad',
                                onTap: () => _onAnswerSelected('sad'),
                                showLabel: false,
                              ),
                              PhotoAnswerCard(
                                imageAsset: 'assets/images/math-func/angry.jpg',
                                label: const LocalizedText('තරහයි', ta: 'கோபம்', en: 'Angry').current,
                                isSelected: _selectedAnswer == 'angry',
                                onTap: () => _onAnswerSelected('angry'),
                                showLabel: false,
                              ),
                              PhotoAnswerCard(
                                imageAsset:
                                    'assets/images/math-func/scared.jpg',
                                label: const LocalizedText('බයයි', ta: 'பயம்', en: 'Scared').current,
                                isSelected: _selectedAnswer == 'scared',
                                onTap: () => _onAnswerSelected('scared'),
                                showLabel: false,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Replay & Next Buttons
          Positioned(
            bottom: 8,
            right: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
}
