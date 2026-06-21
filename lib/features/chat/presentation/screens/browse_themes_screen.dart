import 'package:flutter/material.dart';
import '../widgets/chat_themes.dart';

class BrowseThemesScreen extends StatefulWidget {
  final String roomId;
  final ChatTheme initialTheme;
  final ValueChanged<ChatTheme> onThemeSelected;

  const BrowseThemesScreen({
    super.key,
    required this.roomId,
    required this.initialTheme,
    required this.onThemeSelected,
  });

  @override
  State<BrowseThemesScreen> createState() => _BrowseThemesScreenState();
}

class _BrowseThemesScreenState extends State<BrowseThemesScreen> {
  late ChatTheme _selectedTheme;

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.initialTheme;
  }

  void _selectTheme(ChatTheme theme) async {
    setState(() {
      _selectedTheme = theme;
    });
    await ChatThemes.setThemeForRoom(widget.roomId, theme.id);
    widget.onThemeSelected(theme);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _selectedTheme.backgroundColor.computeLuminance() < 0.3;

    return Scaffold(
      backgroundColor: const Color(0xFF182533), // Elegant Dark Blue Telegram-like Background
      appBar: AppBar(
        title: const Text(
          'Browse Themes',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1E2D3E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.orangeAccent),
            onPressed: () {
              // Just a dummy micro-animation for theme switching toggle in preview
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Theme list header
          const Padding(
            padding: EdgeInsets.only(left: 20, top: 20, bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select theme',
                style: TextStyle(
                  color: Color(0xFF38BDF8),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Theme selection Grid
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                itemCount: ChatThemes.availableThemes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final theme = ChatThemes.availableThemes[index];
                  final isSelected = theme.id == _selectedTheme.id;

                  return GestureDetector(
                    onTap: () => _selectTheme(theme),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2D3E),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: const Color(0xFF38BDF8).withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Column(
                          children: [
                            // Miniature Chat Background Preview
                            Expanded(
                              child: Container(
                                color: theme.backgroundColor,
                                child: Stack(
                                  children: [
                                    // Custom Painted Mini Doodle Background
                                    Positioned.fill(
                                      child: DoodleBackground(themeId: theme.id, child: const SizedBox()),
                                    ),
                                    // Mini Sender Bubble
                                    Positioned(
                                      top: 15,
                                      right: 8,
                                      child: Container(
                                        width: 50,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: theme.senderBubbleGradient,
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Mini Receiver Bubble
                                    Positioned(
                                      top: 38,
                                      left: 8,
                                      child: Container(
                                        width: 50,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: theme.receiverBubbleColor,
                                          borderRadius: const BorderRadius.only(
                                            topRight: Radius.circular(8),
                                            bottomLeft: Radius.circular(8),
                                            bottomRight: Radius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Theme Emojis at the bottom
                                    Positioned(
                                      bottom: 6,
                                      left: 0,
                                      right: 0,
                                      child: Center(
                                        child: Text(
                                          theme.previewEmoji,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Theme Name
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              color: const Color(0xFF101726),
                              width: double.infinity,
                              child: Text(
                                theme.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const Divider(color: Colors.white12, height: 1),

          // Live Chat Room Preview Section at the bottom
          Expanded(
            flex: 5,
            child: Container(
              color: _selectedTheme.backgroundColor,
              width: double.infinity,
              child: Stack(
                children: [
                  // Doodle Background
                  Positioned.fill(
                    child: DoodleBackground(themeId: _selectedTheme.id, child: const SizedBox()),
                  ),
                  // Chat preview bubbles
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Receiver Bubble
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedTheme.receiverBubbleColor,
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Good morning! ',
                                      style: TextStyle(color: Colors.white, fontSize: 15),
                                    ),
                                    const Text('👏', style: TextStyle(fontSize: 14)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Do you know what time it is?',
                                      style: TextStyle(color: Colors.white, fontSize: 15),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '14:09',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.5),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Sender Bubble
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _selectedTheme.senderBubbleGradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "It's morning in Tokyo ",
                                  style: TextStyle(color: Colors.white, fontSize: 15),
                                ),
                                const Text('😎', style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 8),
                                Text(
                                  '14:24',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.done_all, color: Colors.white, size: 14),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
