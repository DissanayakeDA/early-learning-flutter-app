import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A one-time, full "all games completed" celebration dialog with a
/// scattered emoji background. Shown via [showOnce], which checks and
/// persists a SharedPreferences flag so it only ever appears the first time.
class JourneyCelebrationDialog extends StatelessWidget {
  const JourneyCelebrationDialog({
    required this.title,
    required this.subtitle,
    required this.points,
    required this.buttonText,
    super.key,
  });

  final String title;
  final String subtitle;
  final int? points;
  final String buttonText;

  static const List<String> _kCelebrationEmojis = [
    '🎉',
    '🎈',
    '🌟',
    '🎊',
    '🥳',
    '⭐',
    '🏆',
    '✨',
  ];

  static const List<Offset> _kEmojiPositions = [
    Offset(0.06, 0.08),
    Offset(0.80, 0.10),
    Offset(0.15, 0.78),
    Offset(0.85, 0.80),
    Offset(0.50, 0.05),
    Offset(0.05, 0.45),
    Offset(0.88, 0.45),
    Offset(0.50, 0.90),
  ];

  /// Shows the dialog only the first time ever, gated by [prefsKey] in
  /// SharedPreferences. Returns true if the dialog was shown.
  static Future<bool> showOnce(
    BuildContext context, {
    required String prefsKey,
    required String title,
    required String subtitle,
    required int? points,
    String buttonText = 'ඊළඟට',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(prefsKey) == true) return false;
    await prefs.setBool(prefsKey, true);

    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => JourneyCelebrationDialog(
        title: title,
        subtitle: subtitle,
        points: points,
        buttonText: buttonText,
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF8E24AA).withOpacity(0.12),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            for (final offset in _kEmojiPositions)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment(
                    offset.dx * 2 - 1,
                    offset.dy * 2 - 1,
                  ),
                  child: Text(
                    _kCelebrationEmojis[_kEmojiPositions.indexOf(offset) %
                        _kCelebrationEmojis.length],
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 20,
                        offset: Offset(0, 10)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF6A1B9A)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF424242)),
                    ),
                    if (points != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'ලකුණු: $points ⭐',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFE65100)),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8E24AA),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(buttonText,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w900)),
                            const SizedBox(width: 6),
                            const Icon(Icons.celebration_rounded),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
