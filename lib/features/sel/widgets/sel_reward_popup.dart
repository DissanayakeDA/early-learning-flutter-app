import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/math_dub.dart';
import '../../numeracy/widgets/math_theme.dart';

class SelRewardPopup extends StatefulWidget {
  const SelRewardPopup({
    required this.onBackToHome,
    super.key,
  });

  final VoidCallback onBackToHome;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBackToHome,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelRewardPopup(onBackToHome: onBackToHome),
    );
  }

  @override
  State<SelRewardPopup> createState() => _SelRewardPopupState();
}

class _SelRewardPopupState extends State<SelRewardPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    MathDub.isSpeaking.addListener(_onVoiceStateChanged);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    MathDub.isSpeaking.removeListener(_onVoiceStateChanged);
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _onVoiceStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.of(context).size.height * 0.85;
    final buttonEnabled = !MathDub.isSpeaking.value;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxDialogHeight, maxWidth: 280),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAssets.lottie(
              'assets/images/math-func/basic/congratualtions.json',
              height: 90,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: AnimatedBuilder(
                animation: _scaleAnim,
                builder: (context, child) => Transform.scale(
                  scale: _scaleAnim.value,
                  child: child,
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kMathGreenBottom,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    elevation: 6,
                    shadowColor: kMathGreenBottom.withValues(alpha: 0.5),
                  ),
                  onPressed: buttonEnabled ? widget.onBackToHome : null,
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text(
                    const LocalizedText('මගේ හිත වෙත', ta: 'என் உணர்வுகள்', en: 'My Feelings').current,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
