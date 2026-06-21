import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../core/localization/localized_text.dart';

/// Compact, square "you got it right" popup for SEL activities. Shows a heart
/// badge, a "+10 ❤️" points pill, and a back arrow that returns to the SEL
/// home page.
class SelRewardPopup extends StatefulWidget {
  const SelRewardPopup({
    required this.onBackToHome,
    this.showPoints = true,
    this.showPointsFuture,
    super.key,
  });

  final VoidCallback onBackToHome;

  /// Whether to show the "+10 ❤️" badge. Only true the first time a child
  /// completes a given activity — replays afterwards don't award points.
  final bool showPoints;

  /// Optional future that resolves to the real first-completion status once
  /// the backend sync finishes. When provided, the popup opens immediately
  /// using [showPoints] as an optimistic guess and quietly updates if the
  /// resolved value differs, instead of blocking on the network call.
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            width: 200,
            height: 200,
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFF3CD),
                    border:
                        Border.all(color: const Color(0xFFFFD700), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0xFFFFD700),
                          blurRadius: 12,
                          spreadRadius: 1),
                    ],
                  ),
                  child: const Center(
                      child: Text('❤️', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(height: 6),
                Text(
                  const LocalizedText('ඔයා එක කළා!', ta: 'நீ செய்தாய்!', en: 'You did it!').current,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE53935)),
                ),
                if (_showPoints) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFFE53935), width: 2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+10',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFE53935)),
                        ),
                        SizedBox(width: 4),
                        Text('❤️', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE65100),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onPressed: widget.onBackToHome,
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: Text(const LocalizedText('මගේ හිත වෙත', ta: 'என் உணர்வுகள்', en: 'My Feelings').current),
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
