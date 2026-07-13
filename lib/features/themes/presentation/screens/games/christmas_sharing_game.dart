import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'christmas_grand_finale_screen.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../widgets/christmas_decorations.dart';

class ChristmasSharingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const ChristmasSharingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<ChristmasSharingGame> createState() => _ChristmasSharingGameState();
}

class _ChristmasSharingGameState extends State<ChristmasSharingGame>
    with TickerProviderStateMixin {
  bool _isNarrating = true;
  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<Map<String, dynamic>> _itemsToShare = [
    {'id': 'gift', 'emoji': '🎁', 'label': 'තෑග්ග'},
    {'id': 'candy', 'emoji': '🍬', 'label': 'කැන්ඩි'},
    {'id': 'star', 'emoji': '⭐', 'label': 'තරුව'},
  ];

  final Set<String> _sharedItems = {};

  @override
  void initState() {
    super.initState();
    
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final duration = await ThemeSounds.playPrompt('audio/themes/christmas_sharing_prompt.mp3');
      Future.delayed(duration, () {
        if (mounted) setState(() => _isNarrating = false);
      });
    });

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
    _successCtrl.dispose();
    super.dispose();
  }

  String get _speechText {
    if (_sharedItems.length == _itemsToShare.length) {
      return 'ගොඩක් හොඳයි! යාළුවන්ට උදව් කරන එක හරිම වටිනවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemShared(String id) {
    if (_sharedItems.contains(id)) return;

    setState(() {
      _sharedItems.add(id);
    });

    if (_sharedItems.length == _itemsToShare.length) {
      ThemeSounds.play('audio/themes/christmas_sharing_completed.mp3');
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    } else {
      ThemeSounds.playCorrectVoice();
    }
  }

    Widget _buildGuideOverlay() {
    if (_sharedItems.length == _itemsToShare.length) return const SizedBox.shrink();

    String? targetId;
    int fromIndex = 0;
    for (int i = 0; i < _itemsToShare.length; i++) {
       if (!_sharedItems.contains(_itemsToShare[i]['id'])) {
          targetId = _itemsToShare[i]['id'] as String;
          fromIndex = i;
          break;
       }
    }

    if (targetId == null) return const SizedBox.shrink();

    final startX = (fromIndex - (_itemsToShare.length - 1)/2.0) * 0.6; 
    
    return Positioned.fill(
      child: AvuruduTeacherGuideOverlay(
        key: ValueKey(targetId),
        action: AvuruduGuideAction.drag,
        start: Alignment(startX, 0.72),
        end: const Alignment(0.0, -0.08),
        targets: [
          Alignment(startX, 0.72),
          const Alignment(0.0, -0.08),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _sharedItems.length == _itemsToShare.length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
      ),
      body: IgnorePointer(ignoring: _isNarrating, child: ChristmasBackground(
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) ChristmasInstructionCard(
                onPlayPrompt: () => ThemeSounds.play('audio/themes/christmas_sharing_prompt.mp3'),
                child: Text(
_speechText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1F2B),
                  ),
                ),
              ),

              // --- Friend / Sharing Zone ---
              Expanded(
                flex: 3,
                child: Center(
                  child: isCompleted
                      ? ScaleTransition(
                          scale: _successAnim,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('👧💖👦', style: TextStyle(fontSize: 100)),
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFFFD166), width: 2),
                                ),
                                child: const Text(
                                  'යාළුවොත් එක්ක සතුටින්!',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF7A1F2B)),
                                ),
                              ),
                            ],
                          ),
                        )
                      : DragTarget<String>(
                          onWillAcceptWithDetails: (details) => !_sharedItems.contains(details.data),
                          onAcceptWithDetails: (details) => _onItemShared(details.data),
                          builder: (context, candidateData, rejectedData) {
                            final isHovering = candidateData.isNotEmpty;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 250,
                              height: 250,
                              decoration: BoxDecoration(
                                color: isHovering ? Colors.white.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isHovering ? const Color(0xFFFFD166) : Colors.white60,
                                  width: isHovering ? 8 : 4.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isHovering
                                        ? const Color(0xFFFFD166).withValues(alpha: 0.4)
                                        : Colors.black12,
                                    blurRadius: isHovering ? 24 : 10,
                                  )
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Text('🧒', style: TextStyle(fontSize: 120)), // Friend emoji
                                  if (isHovering)
                                    const Positioned(
                                      top: 20,
                                      child: Text('❤️', style: TextStyle(fontSize: 44)),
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
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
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
                              children: _itemsToShare.map((item) {
                                final id = item['id'] as String;
                                if (_sharedItems.contains(id)) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                                    child: SizedBox(width: 80, height: 80),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Draggable<String>(
                                    data: id,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(item['emoji'], style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item['emoji'], style: const TextStyle(fontSize: 60)),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFFFFD166).withValues(alpha: 0.6),
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 6,
                                              offset: Offset(0, 3))
                                        ],
                                      ),
                                      child: Text(item['emoji'], style: const TextStyle(fontSize: 60)),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }
}
