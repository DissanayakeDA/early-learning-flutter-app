import 'dart:ui';
import 'package:flutter/material.dart';

import 'math_theme.dart';

class RewardPopup extends StatelessWidget {
  const RewardPopup({
    required this.badgeEmoji,
    required this.badgeName,
    required this.subtitle,
    required this.buttonText,
    required this.onPressed,
    this.extra,
    super.key,
  });

  final String badgeEmoji;
  final String badgeName;
  final String subtitle;
  final String buttonText;
  final VoidCallback onPressed;

  /// Optional extra widget shown above the action button (e.g. a progress
  /// indicator).
  final Widget? extra;

  static Future<void> show(
    BuildContext context, {
    required String badgeEmoji,
    required String badgeName,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
    Widget? extra,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RewardPopup(
        badgeEmoji: badgeEmoji,
        badgeName: badgeName,
        subtitle: subtitle,
        buttonText: buttonText,
        onPressed: onPressed,
        extra: extra,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFF3CD),
                    border:
                        Border.all(color: const Color(0xFFFFD700), width: 5),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0xFFFFD700),
                          blurRadius: 24,
                          spreadRadius: 2),
                    ],
                  ),
                  child: Center(
                      child: Text(badgeEmoji,
                          style: const TextStyle(fontSize: 56))),
                ),
                const SizedBox(height: 16),
                Text(
                  badgeName,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: kMathRed),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.5),
                ),
                if (extra != null) ...[
                  const SizedBox(height: 16),
                  extra!,
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kMathGreenBottom,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: onPressed,
                    child: Text(buttonText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
