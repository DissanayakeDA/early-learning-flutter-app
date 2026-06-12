import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class AnswerFeedbackPopup extends StatefulWidget {
  final VoidCallback onNext;
  final String buttonText;

  const AnswerFeedbackPopup({
    super.key,
    required this.onNext,
    this.buttonText = 'ඊළඟට  ➜',
  });

  @override
  State<AnswerFeedbackPopup> createState() => _AnswerFeedbackPopupState();
}

class _AnswerFeedbackPopupState extends State<AnswerFeedbackPopup>
    with TickerProviderStateMixin {
  late final AnimationController _successController;
  late final Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _successAnim = CurvedAnimation(
      parent: _successController,
      curve: Curves.elasticOut,
    );

    _successController.forward(from: 0);
  }

  @override
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildSuccessOverlay(),
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildNextButton(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    return ScaleTransition(
      scale: _successAnim,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 60),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: Colors.white.withOpacity(0.6), width: 1.5),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onNext,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      widget.buttonText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D5016),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _successController,
        builder: (context, _) {
          final t = _successController.value;
          return Opacity(
            opacity: (t < 0.6 ? t / 0.6 : (1 - t) / 0.4).clamp(0.0, 1.0),
            child: Stack(
              children: const [
                _StarParticle(top: 0.15, left: 0.1, emoji: '⭐'),
                _StarParticle(top: 0.12, left: 0.8, emoji: '🌟'),
                _StarParticle(top: 0.25, left: 0.5, emoji: '✨'),
                _StarParticle(top: 0.35, left: 0.2, emoji: '⭐'),
                _StarParticle(top: 0.3, left: 0.75, emoji: '🌟'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StarParticle extends StatelessWidget {
  const _StarParticle({
    required this.top,
    required this.left,
    required this.emoji,
  });

  final double top;
  final double left;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Positioned(
      top: size.height * top,
      left: size.width * left,
      child: Text(emoji, style: const TextStyle(fontSize: 48)),
    );
  }
}
