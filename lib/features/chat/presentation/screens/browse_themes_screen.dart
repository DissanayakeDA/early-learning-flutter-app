import 'package:flutter/material.dart';
import 'dart:ui';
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
      extendBodyBehindAppBar: true,
      backgroundColor: _selectedTheme.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 24),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Browse Themes',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.orangeAccent),
                        onPressed: () {
                          // Dummy animation trigger
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: DoodleBackground(
        themeId: _selectedTheme.id,
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight + 28),
            // Theme list header
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 12, bottom: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select theme',
                  style: TextStyle(
                    color: _selectedTheme.quoteAccentColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Theme selection Grid
            Expanded(
              flex: 8,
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
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.quoteAccentColor : Colors.white.withValues(alpha: 0.1),
                            width: isSelected ? 3.0 : 1.0,
                          ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color: theme.quoteAccentColor.withValues(alpha: 0.4),
                                blurRadius: 12,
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
                                color: Colors.black.withValues(alpha: 0.65),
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

            Container(
              height: 1,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.0,
                  ),
                ),
              ),
            ),

            // Live Chat Room Preview Section at the bottom
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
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
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 0.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Good morning! ',
                                  style: TextStyle(color: _selectedTheme.receiverTextColor, fontSize: 15),
                                ),
                                const Text('👏', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Do you know what time it is?',
                                  style: TextStyle(color: _selectedTheme.receiverTextColor, fontSize: 15),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '14:09',
                                  style: TextStyle(
                                    color: _selectedTheme.receiverTextColor.withValues(alpha: 0.5),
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
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "It's morning in Tokyo ",
                              style: TextStyle(color: _selectedTheme.senderTextColor, fontSize: 15),
                            ),
                            const Text('😎', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 8),
                            Text(
                              '14:24',
                              style: TextStyle(
                                  color: _selectedTheme.senderTextColor.withValues(alpha: 0.7),
                                  fontSize: 11),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.done_all, color: _selectedTheme.senderTextColor, size: 14),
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
