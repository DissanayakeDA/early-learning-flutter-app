import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/assets/app_assets.dart';

class ChatTheme {
  final String id;
  final String name;
  final Color appBarColor;
  final Color backgroundColor;
  final List<Color> senderBubbleGradient;
  final Color receiverBubbleColor;
  final Color textColor;
  final Color senderTextColor;
  final Color receiverTextColor;
  final String previewEmoji;
  final Color quoteAccentColor;

  const ChatTheme({
    required this.id,
    required this.name,
    required this.appBarColor,
    required this.backgroundColor,
    required this.senderBubbleGradient,
    required this.receiverBubbleColor,
    required this.textColor,
    this.senderTextColor = Colors.white,
    this.receiverTextColor = Colors.white,
    required this.previewEmoji,
    required this.quoteAccentColor,
  });
}

class ChatThemes {
  static const List<ChatTheme> availableThemes = [
    ChatTheme(
      id: 'classic_blue',
      name: 'Classic Blue',
      appBarColor: Color(0xFF1E293B), // Slate 800
      backgroundColor: Color(0xFF0F172A), // Slate 900
      senderBubbleGradient: [Color(0xFF2563EB), Color(0xFF1D4ED8)], // Blue 600 -> Blue 700
      receiverBubbleColor: Color(0xFF1E293B),
      textColor: Colors.white,
      previewEmoji: '🏠',
      quoteAccentColor: Color(0xFF60A5FA), // Sky Blue 400
    ),
    ChatTheme(
      id: 'forest_green',
      name: 'Forest Green',
      appBarColor: Color(0xFF14532D), // Green 900
      backgroundColor: Color(0xFF064E3B), // Teal 900
      senderBubbleGradient: [Color(0xFF059669), Color(0xFF047857)], // Emerald 600 -> Emerald 700
      receiverBubbleColor: Color(0xFF022C22),
      textColor: Colors.white,
      previewEmoji: '🐰',
      quoteAccentColor: Color(0xFF34D399), // Emerald 400
    ),
    ChatTheme(
      id: 'cyberpunk',
      name: 'Cyber Midnight',
      appBarColor: Color(0xFF311042),
      backgroundColor: Color(0xFF12051E),
      senderBubbleGradient: [Color(0xFFD946EF), Color(0xFF8B5CF6)], // Fuchsia -> Purple
      receiverBubbleColor: Color(0xFF220C3B),
      textColor: Colors.white,
      previewEmoji: '💜',
      quoteAccentColor: Color(0xFFF472B6), // Pink 400
    ),
    ChatTheme(
      id: 'ocean_ice',
      name: 'Ocean Breeze',
      appBarColor: Color(0xFF0B3142),
      backgroundColor: Color(0xFF041B26),
      senderBubbleGradient: [Color(0xFF06B6D4), Color(0xFF0284C7)], // Cyan -> Sky Blue
      receiverBubbleColor: Color(0xFF0D2D3E),
      textColor: Colors.white,
      previewEmoji: '⛄',
      quoteAccentColor: Color(0xFF22D3EE), // Cyan 400
    ),
    ChatTheme(
      id: 'sunset_rose',
      name: 'Sunset Glow',
      appBarColor: Color(0xFF4C0519), // Rose 950
      backgroundColor: Color(0xFF31000E),
      senderBubbleGradient: [Color(0xFFF43F5E), Color(0xFFD946EF)], // Rose -> Fuchsia
      receiverBubbleColor: Color(0xFF500724),
      textColor: Colors.white,
      previewEmoji: '🌷',
      quoteAccentColor: Color(0xFFFB7185), // Rose 400
    ),
    ChatTheme(
      id: 'arcade_neon',
      name: 'Arcade Retro',
      appBarColor: Color(0xFF1E1E2F),
      backgroundColor: Color(0xFF0F0F1A),
      senderBubbleGradient: [Color(0xFFF59E0B), Color(0xFFEF4444)], // Amber -> Red
      receiverBubbleColor: Color(0xFF1E1E2F),
      textColor: Colors.white,
      previewEmoji: '🎮',
      quoteAccentColor: Color(0xFFFBBF24), // Amber 400
    ),
  ];

  static Future<ChatTheme> getThemeForRoom(String roomId) async {
    final prefs = await SharedPreferences.getInstance();
    final themeId = prefs.getString('chat_theme_$roomId') ?? 'classic_blue';
    return availableThemes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => availableThemes.first,
    );
  }

  static Future<void> setThemeForRoom(String roomId, String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chat_theme_$roomId', themeId);
  }
}

class DoodleBackground extends StatelessWidget {
  final String themeId;
  final Widget child;

  const DoodleBackground({
    super.key,
    required this.themeId,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final String assetPath;

    switch (themeId) {
      case 'arcade_neon':
        assetPath = 'assets/images/background/theme_retro_geek.png';
        break;
      case 'classic_blue':
        assetPath = 'assets/images/background/theme_space_wars.png';
        break;
      case 'forest_green':
        assetPath = 'assets/images/background/theme_cute_animals.png';
        break;
      case 'cyberpunk':
        assetPath = 'assets/images/background/theme_math_formulas.png';
        break;
      case 'ocean_ice':
        assetPath = 'assets/images/background/theme_space_wars.png';
        break;
      case 'sunset_rose':
        assetPath = 'assets/images/background/theme_cute_animals.png';
        break;
      default:
        assetPath = 'assets/images/background/theme_space_wars.png';
    }

    final theme = ChatThemes.availableThemes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => ChatThemes.availableThemes.first,
    );

    return Container(
      color: theme.backgroundColor,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image(image: AppAssets.image(
              assetPath),
              fit: BoxFit.cover,
            ),
          ),
          // Subtle overlay to ensure chat bubble text readability
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.15),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
