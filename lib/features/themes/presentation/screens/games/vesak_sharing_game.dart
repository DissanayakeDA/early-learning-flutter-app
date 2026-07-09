import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import '../../../../../core/utils/theme_sounds.dart';
import 'avurudu_completion_screen.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'vesak_grand_finale_screen.dart';
import 'dart:math';
import '../../widgets/auto_navigate_overlay.dart';
import '../../../../../core/assets/app_assets.dart';

class VesakSharingGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const VesakSharingGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<VesakSharingGame> createState() => _VesakSharingGameState();
}

class _VesakSharingGameState extends State<VesakSharingGame>
    with TickerProviderStateMixin {

  late AnimationController _successCtrl;
  late Animation<double> _successAnim;

  final List<Map<String, dynamic>> _itemsToShare = [
    {'id': 'rice', 'emoji': '🍚', 'label': 'බත්'},
    {'id': 'drink', 'emoji': '🥤', 'label': 'බීම'},
    {'id': 'icecream', 'emoji': '🍦', 'label': 'අයිස්ක්‍රීම්'},
  ];

  final Set<String> _sharedItems = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(0.0, 0.72),
        end: const Alignment(0.0, -0.08),
        targets: const [
          Alignment(-0.42, 0.72),
          Alignment(0.0, 0.72),
          Alignment(0.42, 0.72),
          Alignment(0.0, -0.08),
        ],
      );
    });
    ThemeSounds.play('audio/themes/vesak_sharing_prompt.mp3');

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
      return 'ගොඩක් හොඳයි! දන්සැල් දෙන එක හරිම වටිනවා.';
    }
    return widget.activity.voicePrompt;
  }

  void _onItemShared(String id) {
    if (_sharedItems.contains(id)) return;

    setState(() {
      _sharedItems.add(id);
    });

    if (_sharedItems.length == _itemsToShare.length) {
      ThemeSounds.playCorrectVoice();
      widget.activity.isCompleted = true;
      _successCtrl.forward();
    }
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1D3557), // Dark blue
              Color(0xFF457B9D), // Light blue
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Instruction Card ---
              if (AvuruduTeacherGuideConfig.showLegacySpeechBubble) Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F0),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                        onTap: () => ThemeSounds.play('audio/themes/vesak_sharing_prompt.mp3'),
                        child: Image(image: AppAssets.image('assets/images/items_and_objects/fairy_guide.png'),
                            height: 65,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text('🧚',
                                style: TextStyle(fontSize: 42))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
_speechText,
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
                              const Text('👧💖👦',
                                  style: TextStyle(fontSize: 100)),
                              const SizedBox(height: 20),
                              const Text(
                                'යාළුවොත් එක්ක සතුටින්!',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1D3557)),
                              ),
                            ],
                          ),
                        )
                      : DragTarget<String>(
                          onWillAcceptWithDetails: (details) =>
                              !_sharedItems.contains(details.data),
                          onAcceptWithDetails: (details) =>
                              _onItemShared(details.data),
                          builder: (context, candidateData, rejectedData) {
                            final isHovering = candidateData.isNotEmpty;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 250,
                              height: 250,
                              decoration: BoxDecoration(
                                color: isHovering
                                    ? Colors.white54
                                    : Colors.white30,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isHovering
                                      ? const Color(0xFFE63946)
                                      : Colors.white60,
                                  width: isHovering ? 8 : 4,
                                ),
                                boxShadow: isHovering
                                    ? const [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 20)
                                      ]
                                    : [],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Text('🧒',
                                      style: TextStyle(
                                          fontSize: 120)), // Friend emoji
                                  if (isHovering)
                                    const Positioned(
                                      top: 20,
                                      child: Text('❤️',
                                          style: TextStyle(fontSize: 40)),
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
                        Border.all(color: const Color(0xFFFFD166), width: 3),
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
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 16.0),
                                    child: SizedBox(width: 80, height: 80),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Draggable<String>(
                                    data: id,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Text(item['emoji'],
                                          style: const TextStyle(fontSize: 80)),
                                    ),
                                    childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: Text(item['emoji'],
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
                                      child: Text(item['emoji'],
                                          style: const TextStyle(fontSize: 60)),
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
      ),
    );
  }
}
