import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../numeracy/widgets/shared_next_button.dart';

class ShareToyVideoScene extends StatefulWidget {
  const ShareToyVideoScene({super.key});

  @override
  State<ShareToyVideoScene> createState() => _ShareToyVideoSceneState();
}

class _ShareToyVideoSceneState extends State<ShareToyVideoScene> {
  late VideoPlayerController _controller;
  bool _isVideoCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/images/math-func/feelings.mp4')
      ..initialize().then((_) {
        // Ensure the first frame is shown after the video is initialized
        setState(() {});
        _controller.play();
      });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    if (_controller.value.position == _controller.value.duration && _controller.value.duration > Duration.zero) {
      if (!_isVideoCompleted) {
        setState(() {
          _isVideoCompleted = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoListener);
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).popUntil((route) => route.isFirst);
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
          
          
          
          // Exit Button
          if (_isVideoCompleted)
            Positioned(
              bottom: 24,
              right: 24,
              child: SharedNextButton(
                onPressed: _finish,
              ),
            ),
        ],
      ),
    );
  }
}
