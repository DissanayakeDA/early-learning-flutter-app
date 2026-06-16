import 'package:flutter/material.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/utils/theme_sounds.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';
import '../../widgets/auto_navigate_overlay.dart';

class DeepawaliSweetTrayGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const DeepawaliSweetTrayGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<DeepawaliSweetTrayGame> createState() => _DeepawaliSweetTrayGameState();
}

class _DeepawaliSweetTrayGameState extends State<DeepawaliSweetTrayGame>
    with TickerProviderStateMixin {
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final int _totalItems = 3;
  int _droppedCount = 0;

  final List<String> _items = ['🥮', '🍡', '🥟'];
  final List<bool> _isDropped = [false, false, false];

  @override
  void initState() {
    super.initState();
    ThemeSounds.play('audio/themes/deepawali_sweet_tray_prompt.mp3');

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_droppedCount == _totalItems) {
      return 'නියමයි! ඔයා දීපාවලි රසකැවිලි තැටිය සාර්ථකව සූදානම් කළා.';
    }
    return 'දීපාවලි මේසයට ලඩ්ඩු සහ රසකැවිලි එකතු කරලා තැටිය සම්පූර්ණ කරමු.';
  }

  void _onItemDropped(int index) {
    if (!_isDropped[index]) {
      setState(() {
        _isDropped[index] = true;
        _droppedCount++;
      });

      if (_droppedCount == _totalItems) {
        ThemeSounds.play('audio/themes/deepawali_sweet_tray_completed.mp3');
        widget.activity.isCompleted = true;
        _successCtrl.forward();
      } else {
        ThemeSounds.playCorrectVoice();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _droppedCount == _totalItems;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFBE0B), // Deepawali Yellow
              Color(0xFFFB5607), // Deepawali Orange
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFF8338EC), width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (isCompleted) {
                            ThemeSounds.play('audio/themes/deepawali_sweet_tray_completed.mp3');
                          } else {
                            ThemeSounds.play('audio/themes/deepawali_sweet_tray_prompt.mp3');
                          }
                        },
                        child: Image.asset('assets/images/fairy_guide.png',
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HighlightedTtsText(
                          text: _speechText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A1F2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Main Game Area (Target) ---
              Expanded(
                flex: 3,
                child: Center(
                  child: DragTarget<int>(
                    onWillAcceptWithDetails: (details) => true,
                    onAcceptWithDetails: (details) {
                      _onItemDropped(details.data);
                    },
                    builder: (context, candidateData, rejectedData) {
                      final isHovering = candidateData.isNotEmpty;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          color: isHovering ? Colors.white54 : Colors.white30,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isHovering
                                ? const Color(0xFF8338EC)
                                : Colors.white60,
                            width: isHovering ? 8 : 4,
                          ),
                          boxShadow: isHovering
                              ? const [
                                  BoxShadow(
                                      color: Colors.black26, blurRadius: 20)
                                ]
                              : [],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_droppedCount == 0)
                              const Center(
                                  child: Text('🍽️',
                                      style: TextStyle(fontSize: 120))),

                            // Show items in the tray
                            if (_droppedCount > 0)
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: List.generate(_items.length, (index) {
                                  if (_isDropped[index]) {
                                    return Text(_items[index],
                                        style: const TextStyle(fontSize: 60));
                                  }
                                  return const SizedBox(width: 60, height: 60);
                                }),
                              ),

                            if (isCompleted)
                              ScaleTransition(
                                scale: _successAnim,
                                child: const Center(
                                  child: Text('✨',
                                      style: TextStyle(fontSize: 150)),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // --- Draggables Area ---
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(24),
                    border:
                        Border.all(color: const Color(0xFF8338EC), width: 3),
                  ),
                  child: isCompleted
                      ? AutoNavigateOverlay(
                          activity: widget.activity, module: widget.module)
                      : Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_items.length, (index) {
                                if (_isDropped[index]) {
                                  return const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 16.0),
                                    child: SizedBox(width: 80, height: 80),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Draggable<int>(
                                    data: index,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 60)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 4,
                                              offset: Offset(0, 2))
                                        ],
                                      ),
                                      child: Text(_items[index],
                                          style: const TextStyle(fontSize: 60)),
                                    ),
                                  ),
                                );
                              }),
                            ),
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
