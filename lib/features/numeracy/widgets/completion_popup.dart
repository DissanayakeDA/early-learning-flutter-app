import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/localization/localized_text.dart';
import 'math_dub.dart';
import 'math_theme.dart';

/// Small completion popup shown when a numeracy activity is finished.
/// Offers "replay" (restart the same activity) and "next" (go back to the
/// level list / continue) actions.
class CompletionPopup extends StatefulWidget {
  const CompletionPopup({
    required this.onReplay,
    required this.onNext,
    this.title,
    this.subtitle,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback onReplay;
  final VoidCallback onNext;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onReplay,
    required VoidCallback onNext,
    String? title,
    String? subtitle,
  }) {
    MathDub.activityComplete();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CompletionPopup(
        onReplay: onReplay,
        onNext: onNext,
        title: title,
        subtitle: subtitle,
      ),
    );
  }

  @override
  State<CompletionPopup> createState() => _CompletionPopupState();
}

class _CompletionPopupState extends State<CompletionPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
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
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTitle = widget.title ??
        LocalizedText('හරිම හොඳයි! 🎉', ta: 'மிகவும் நன்று! 🎉', en: 'Very good! 🎉').current;
    final resolvedSubtitle = widget.subtitle ??
        LocalizedText('ක්‍රියාකාරකම සම්පූර්ණයි!', ta: 'செயல்பாடு முடிந்தது!', en: 'Activity complete!').current;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppAssets.lottie(
              'assets/images/math-func/basic/congratualtions.json',
              height: 120,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kMathGreenBottom,
                      side: const BorderSide(color: kMathGreenBottom, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: widget.onReplay,
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(LocalizedText('ආයෙත්', ta: 'மீண்டும்', en: 'Again').current),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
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
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        textStyle: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                        elevation: 6,
                        shadowColor: kMathGreenBottom.withValues(alpha: 0.5),
                      ),
                      onPressed: widget.onNext,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(LocalizedText('ඊළඟට', ta: 'அடுத்து', en: 'Next').current),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
