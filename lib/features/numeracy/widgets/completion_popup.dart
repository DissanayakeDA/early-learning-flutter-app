import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';
import 'math_dub.dart';
import 'math_theme.dart';

/// Small completion popup shown when a numeracy activity is finished.
/// Offers "replay" (restart the same activity) and "next" (go back to the
/// level list / continue) actions.
class CompletionPopup extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final resolvedTitle = title ??
        LocalizedText('හරිම හොඳයි! 🎉', ta: 'மிகவும் நன்று! 🎉', en: 'Very good! 🎉').current;
    final resolvedSubtitle = subtitle ??
        LocalizedText('ක්‍රියාකාරකම සම්පූර්ණයි!', ta: 'செயல்பாடு முடிந்தது!', en: 'Activity complete!').current;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF3CD),
                border: Border.all(color: const Color(0xFFFFD700), width: 4),
              ),
              child: const Center(
                child: Text('⭐', style: TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              resolvedTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: kMathRed,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              resolvedSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.4),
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
                    onPressed: onReplay,
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(LocalizedText('ආයෙත්', ta: 'மீண்டும்', en: 'Again').current),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kMathGreenBottom,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(LocalizedText('ඊළඟට', ta: 'அடுத்து', en: 'Next').current),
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
