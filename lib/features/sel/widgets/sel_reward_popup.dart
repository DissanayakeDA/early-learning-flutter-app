import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../core/localization/localized_text.dart';
import '../../numeracy/widgets/math_theme.dart';

class SelRewardPopup extends StatefulWidget {
  const SelRewardPopup({
    required this.onBackToHome,
    this.showPoints = true,
    this.showPointsFuture,
    super.key,
  });

  final VoidCallback onBackToHome;
  final bool showPoints;
  final Future<bool>? showPointsFuture;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBackToHome,
    bool showPoints = true,
    Future<bool>? showPointsFuture,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelRewardPopup(
        onBackToHome: onBackToHome,
        showPoints: showPoints,
        showPointsFuture: showPointsFuture,
      ),
    );
  }

  @override
  State<SelRewardPopup> createState() => _SelRewardPopupState();
}

class _SelRewardPopupState extends State<SelRewardPopup> {
  late bool _showPoints = widget.showPoints;

  @override
  void initState() {
    super.initState();
    widget.showPointsFuture?.then((resolved) {
      if (mounted && resolved != _showPoints) {
        setState(() => _showPoints = resolved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.of(context).size.height * 0.85;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxDialogHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/images/math-func/basic/congratualtions.json',
              height: 120,
            ),
            if (_showPoints) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE53935), width: 2),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('+10', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFFE53935))),
                    SizedBox(width: 4),
                    Text('❤️', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kMathGreenBottom,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                onPressed: widget.onBackToHome,
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(const LocalizedText('මගේ හිත වෙත', ta: 'என் உணர்வுகள்', en: 'My Feelings').current),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
