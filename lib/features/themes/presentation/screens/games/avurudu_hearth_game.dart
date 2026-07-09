import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:early_learning_flutter_app/core/audio/media_focus.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../avurudu_node_painters.dart';
import '../../../../../core/assets/app_assets.dart';

// 🔥 Hearth Game — Sorting game where kids categorize items into baskets
class AvuruduHearthGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduHearthGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<AvuruduHearthGame> createState() => _AvuruduHearthGameState();
}

class _AvuruduHearthGameState extends State<AvuruduHearthGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = MediaFocus.voicePlayer();
  bool _isNarrating = false;
  int _narrationToken = 0;
  String _currentActiveType = 'firewood';

  Future<void> _playAudio(String path) async {
    final token = ++_narrationToken;
    if (mounted) setState(() => _isNarrating = true);
    try {
      await _audioPlayer.stop();
      await ThemeSounds.stop();
      if (ThemeSounds.isEnglish) {
        await ThemeSounds.play(path, text: _speechText);
        _unlockNarration(token);
        return;
      }
      final resolvedPath = ThemeSounds.getLocalizedPath(path);
      final actualPath = resolvedPath == 'audio/themes/avurudu_sort_wrong.mp3'
          ? 'audio/wrong.mp3'
          : resolvedPath;
      await _audioPlayer.play(AppAssets.audioSource(actualPath));
      _unlockNarrationWhenComplete(token);
    } catch (e) {
      debugPrint("Error playing audio $path: $e");
      _unlockNarration(token);
    }
  }

  void _unlockNarration(int token) {
    if (mounted && token == _narrationToken) {
      setState(() => _isNarrating = false);
    }
  }

  void _unlockNarrationWhenComplete(int token, {int fallbackSeconds = 10}) {
    Future.any([
      _audioPlayer.onPlayerComplete.first,
      Future.delayed(Duration(seconds: fallbackSeconds)),
    ]).then((_) => _unlockNarration(token));
  }

  Future<void> _waitForAudioOrTimeout({int fallbackSeconds = 8}) async {
    try {
      await Future.any([
        _audioPlayer.onPlayerComplete.first,
        Future.delayed(Duration(seconds: fallbackSeconds)),
      ]);
    } catch (e) {
      debugPrint("Error waiting for audio: $e");
    }
  }

  // List of all items to be sorted
  late List<Map<String, dynamic>> _unsortedItems;
  final Set<String> _sortedItemIds = {};

  // Basket states
  late Map<String, int> _basketCounts;
  final Map<String, int> _basketTargets = {
    'brick': 3,
    'firewood': 4,
    'milk': 2,
    'matchbox': 1,
  };

  // Selected item ID for tap-to-move mode
  String? _selectedItemId;

  // GlobalKeys for dynamic drag-and-drop teacher guide
  final GlobalKey _activeItemKey = GlobalKey();
  final Map<String, GlobalKey> _basketKeys = {
    'firewood': GlobalKey(),
    'brick': GlobalKey(),
    'milk': GlobalKey(),
    'matchbox': GlobalKey(),
  };

  // Interaction feedback states
  bool _showError = false;
  String _errorText = '';
  bool _isCompleted = false;
  int _shakeTriggerIndex = -1; // -1: none, 0-3: basket index
  String? _wrongItemId;

  // Mascot and general animations
  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerGuideForCurrentStep();
    });
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _initGame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playAudio('audio/themes/avurudu_sort_prompt.mp3');
    });

    _brainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainCtrl, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  void _initGame() {
    // Generate the items requested by the user:
    // 3 bricks (ගඩොල්), 2 milk (කිරි), 1 matchbox (ගිනි පෙට්ටිය), 4 firewood (දර)
    final List<Map<String, dynamic>> items = [
      {'id': 'brick_1', 'type': 'brick', 'emoji': '🧱', 'label': 'ගඩොල්'},
      {'id': 'brick_2', 'type': 'brick', 'emoji': '🧱', 'label': 'ගඩොල්'},
      {'id': 'brick_3', 'type': 'brick', 'emoji': '🧱', 'label': 'ගඩොල්'},
      {'id': 'milk_1', 'type': 'milk', 'emoji': '🥛', 'label': 'කිරි'},
      {'id': 'milk_2', 'type': 'milk', 'emoji': '🥛', 'label': 'කිරි'},
      {
        'id': 'matchbox_1',
        'type': 'matchbox',
        'emoji': '📦',
        'label': 'ගිනි පෙට්ටිය'
      },
      {'id': 'firewood_1', 'type': 'firewood', 'emoji': '🪵', 'label': 'දර'},
      {'id': 'firewood_2', 'type': 'firewood', 'emoji': '🪵', 'label': 'දර'},
      {'id': 'firewood_3', 'type': 'firewood', 'emoji': '🪵', 'label': 'දර'},
      {'id': 'firewood_4', 'type': 'firewood', 'emoji': '🪵', 'label': 'දර'},
    ];

    items.shuffle();
    _unsortedItems = items;
    _sortedItemIds.clear();
    _selectedItemId = null;
    _isCompleted = false;
    _currentActiveType = 'firewood';

    _basketCounts = {
      'brick': 0,
      'firewood': 0,
      'milk': 0,
      'matchbox': 0,
    };
  }

  void _triggerGuideForCurrentStep() {
    if (!mounted || _isCompleted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;

        final RenderBox? itemBox = _activeItemKey.currentContext?.findRenderObject() as RenderBox?;
        final basketKey = _basketKeys[_activeSortType];
        final RenderBox? basketBox = basketKey?.currentContext?.findRenderObject() as RenderBox?;

        if (itemBox != null && basketBox != null) {
          final itemPos = itemBox.localToGlobal(Offset.zero);
          final itemSize = itemBox.size;
          final itemCenter = itemPos + Offset(itemSize.width / 2, itemSize.height / 2);

          final basketPos = basketBox.localToGlobal(Offset.zero);
          final basketSize = basketBox.size;
          final basketCenter = basketPos + Offset(basketSize.width / 2, basketSize.height / 2);

          final mediaQuery = MediaQuery.of(context);
          final screenSize = mediaQuery.size;

          final startX = (itemCenter.dx / screenSize.width) * 2 - 1;
          final startY = (itemCenter.dy / screenSize.height) * 2 - 1;
          final startAlign = Alignment(startX, startY);

          final endX = (basketCenter.dx / screenSize.width) * 2 - 1;
          final endY = (basketCenter.dy / screenSize.height) * 2 - 1;
          final endAlign = Alignment(endX, endY);

          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: startAlign,
            end: endAlign,
            targets: [startAlign, endAlign],
          );
        } else {
          // Fallback to top-left basket and center of grid area
          const fallbackStart = Alignment(0.55, 0.65);
          const fallbackEnd = Alignment(-0.55, -0.45);
          showAvuruduTeacherGuide(
            context,
            action: AvuruduGuideAction.drag,
            guideType: TeacherGuideType.hand,
            start: fallbackStart,
            end: fallbackEnd,
            targets: const [fallbackStart, fallbackEnd],
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _audioPlayer.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  String get _activeSortType => _currentActiveType;

  void _handleSortSuccess(String itemId, String type) {
    HapticFeedback.mediumImpact();
    setState(() {
      _sortedItemIds.add(itemId);
      _basketCounts[type] = (_basketCounts[type] ?? 0) + 1;
      _selectedItemId = null;
      _showError = false;
    });

    // Check if all sorted
    bool allSorted = true;
    _basketTargets.forEach((key, target) {
      if ((_basketCounts[key] ?? 0) < target) {
        allSorted = false;
      }
    });

    if (allSorted) {
      _playAudio('audio/themes/avurudu_sort_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 15).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
          });
          _successCtrl.forward();
          Future.delayed(const Duration(seconds: 4), () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AvuruduCompletionScreen(
                      completedActivity: widget.activity,
                      module: widget.module,
                    ),
                  ),
                );
              }
            });
        }
      });
    } else {
      final target = _basketTargets[type] ?? 0;
      final current = _basketCounts[type] ?? 0;

      if (current >= target) {
        String nextActive = 'firewood';
        String audioPath = '';

        if (type == 'firewood') {
          nextActive = 'brick';
          audioPath = 'audio/themes/avurudu_sort_wood_done.mp3';
        } else if (type == 'brick') {
          nextActive = 'milk';
          audioPath = 'audio/themes/avurudu_sort_bricks_done.mp3';
        } else if (type == 'milk') {
          nextActive = 'matchbox';
          audioPath = 'audio/themes/avurudu_sort_milk_done.mp3';
        }

        _playAudio(audioPath);
        _waitForAudioOrTimeout(fallbackSeconds: 12).then((_) {
          if (mounted) {
            setState(() {
              _currentActiveType = nextActive;
            });
            _triggerGuideForCurrentStep();
          }
        });
      } else {
        // Remain silent on intermediate item drops to avoid robotic voice
      }
    }
  }

  void _handleSortFailure(int basketIndex, String itemLabel, {String? itemId}) {
    HapticFeedback.vibrate();
    setState(() {
      _shakeTriggerIndex = basketIndex;
      if (itemId != null) {
        _wrongItemId = itemId;
      }
      _showError = true;
      _errorText = ThemeLocalizer.translate(
              'hearth_err_not_fit', '❌ "{item}" ඒ කූඩයට ගැලපෙන්නේ නැහැ!')
          .replaceFirst('{item}', _localizedLabel(itemLabel));
    });
    _playAudio('audio/themes/avurudu_sort_wrong.mp3');

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _wrongItemId = null;
          _showError = false;
        });
      }
    });
  }

  void _onBasketTap(int index, String basketType) {
    if (_isCompleted || _selectedItemId == null) {
      setState(() {
        _showError = true;
        _errorText = ThemeLocalizer.translate(
            'hearth_err_select_first', '☝️ මුලින්ම මැදින් බඩුවක් තෝරන්න!');
      });
      // Removed TTS speak to avoid robotic voice
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _showError = false;
          });
        }
      });
      return;
    }

    final selectedItem =
        _unsortedItems.firstWhere((item) => item['id'] == _selectedItemId);
    final selectedType = selectedItem['type'] as String;
    final activeType = _activeSortType;

    if (selectedType != activeType) {
      String wrongMsg = '';
      if (activeType == 'firewood') {
        wrongMsg = ThemeLocalizer.translate(
            'hearth_sort_firewood_first', '❌ මුලින්ම දර ලී ටික වර්ග කරමු!');
      } else if (activeType == 'brick') {
        wrongMsg = ThemeLocalizer.translate(
            'hearth_sort_brick_now', '🧱 දැන් ගඩොල් ටික වර්ග කරමු!');
      } else if (activeType == 'milk') {
        wrongMsg = ThemeLocalizer.translate(
            'hearth_sort_milk_now', '🥛 දැන් කිරි වීදුරු ටික වර්ග කරමු!');
      } else {
        wrongMsg = ThemeLocalizer.translate(
            'hearth_sort_match_last', '📦 අන්තිමට ගිනිපෙට්ටිය වර්ග කරමු!');
      }
      setState(() {
        _wrongItemId = _selectedItemId;
        _selectedItemId = null;
        _showError = true;
        _errorText = wrongMsg;
      });
      _playAudio('audio/themes/avurudu_sort_wrong.mp3');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _wrongItemId = null;
            _showError = false;
          });
        }
      });
      return;
    }

    if (selectedType == basketType) {
      _handleSortSuccess(_selectedItemId!, basketType);
    } else {
      _handleSortFailure(index, selectedItem['label'] as String, itemId: _selectedItemId);
      setState(() {
        _selectedItemId = null;
      });
    }
  }

  String _localizedLabel(String label) {
    switch (label) {
      case 'ගඩොල්':
        return ThemeLocalizer.translate('hearth_label_brick', label);
      case 'කිරි':
        return ThemeLocalizer.translate('hearth_label_milk', label);
      case 'ගිනි පෙට්ටිය':
        return ThemeLocalizer.translate('hearth_label_matchbox', label);
      case 'දර':
        return ThemeLocalizer.translate('hearth_label_firewood', label);
    }
    return label;
  }

  String _pickBasketText(String key, String fallback, String itemLabel) {
    return ThemeLocalizer.translate(key, fallback)
        .replaceFirst('{item}', _localizedLabel(itemLabel));
  }

  String get _speechText {
    if (_isCompleted) {
      return ThemeLocalizer.translate('hearth_done',
          '🎉 නියමයි! අවුරුදු උදාවට අවශ්‍ය බඩු ටික ඔක්කොම ලස්සනට ලෑස්ති කරගත්තා! ඊළඟට යමු!');
    }
    if (_showError) {
      return _errorText;
    }

    final activeType = _activeSortType;
    if (activeType == 'firewood') {
      if (_selectedItemId != null) {
        final item =
            _unsortedItems.firstWhere((i) => i['id'] == _selectedItemId);
        if (item['type'] == 'firewood') {
          return _pickBasketText(
              'hearth_pick_firewood_basket',
              '👉 දැන් "{item}" දාන්න දර කූඩය තෝරන්නකෝ!',
              item['label'] as String);
        } else {
          return ThemeLocalizer.translate('hearth_firewood_first_pick',
              '❌ මුලින්ම දර ලී ටික වර්ග කරමු! දර ලීයක් තෝරන්න.');
        }
      }
      return ThemeLocalizer.translate('hearth_firewood_prompt',
          '🧺 අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය දේවල් වර්ග කරමු! මුලින්ම දර කූඩයට දර ලී ටික වර්ග කරමු!');
    } else if (activeType == 'brick') {
      if (_selectedItemId != null) {
        final item =
            _unsortedItems.firstWhere((i) => i['id'] == _selectedItemId);
        if (item['type'] == 'brick') {
          return _pickBasketText(
              'hearth_pick_brick_basket',
              '👉 දැන් "{item}" දාන්න ගඩොල් කූඩය තෝරන්නකෝ!',
              item['label'] as String);
        } else {
          return ThemeLocalizer.translate('hearth_brick_now_pick',
              '❌ දැන් ගඩොල් ටික වර්ග කරමු! ගඩොල් කැටයක් තෝරන්න.');
        }
      }
      return ThemeLocalizer.translate(
          'hearth_brick_prompt', '🧱 දැන් ගඩොල් කූඩයට ගඩොල් ටික වර්ග කරමු!');
    } else if (activeType == 'milk') {
      if (_selectedItemId != null) {
        final item =
            _unsortedItems.firstWhere((i) => i['id'] == _selectedItemId);
        if (item['type'] == 'milk') {
          return _pickBasketText(
              'hearth_pick_milk_basket',
              '👉 දැන් "{item}" දාන්න කිරි කූඩය තෝරන්නකෝ!',
              item['label'] as String);
        } else {
          return ThemeLocalizer.translate('hearth_milk_now_pick',
              '❌ දැන් කිරි වීදුරු ටික වර්ග කරමු! නැවුම් කිරි වීදුරුවක් තෝරන්න.');
        }
      }
      return ThemeLocalizer.translate('hearth_milk_prompt',
          '🥛 දැන් කිරි කූඩයට නැවුම් කිරි වීදුරු ටික වර්ග කරමු!');
    } else {
      if (_selectedItemId != null) {
        final item =
            _unsortedItems.firstWhere((i) => i['id'] == _selectedItemId);
        if (item['type'] == 'matchbox') {
          return _pickBasketText(
              'hearth_pick_match_basket',
              '👉 දැන් "{item}" දාන්න ගිනිපෙට්ටි කූඩය තෝරන්නකෝ!',
              item['label'] as String);
        } else {
          return ThemeLocalizer.translate('hearth_match_last_pick',
              '❌ අන්තිමට ගිනිපෙට්ටිය වර්ග කරමු! ගිනිපෙට්ටිය තෝරන්න.');
        }
      }
      return ThemeLocalizer.translate(
          'hearth_match_prompt', '📦 අන්තිමට ගිනිපෙට්ටිය කූඩයට වර්ග කරමු!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () {
              _playAudio('audio/themes/avurudu_sort_prompt.mp3');
              _triggerGuideForCurrentStep();
            },
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: const Icon(Icons.replay_rounded, key: ValueKey('replay')),
            ),
            tooltip: ThemeLocalizer.translate('replay', 'නැවත අහන්න'),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: const CustomPaint(
              painter: const AvuruduGardenPainter(
                  skyTopColor: Color(0xFFFFCC80),
                  skyMidColor: Color(0xFFFFE0B2),
                  skyBotColor: Color(0xFFFFF9C4),
                  backHillTopColor: Color(0xFFD4E157),
                  foreHillTopColor: Color(0xFFAED581)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Header Mascot / speech bubble ───────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _brainAnim.value),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            GestureDetector(
                                onTap: () {
                                  if (_isCompleted) {
                                    _playAudio(
                                        'audio/themes/avurudu_sort_completed.mp3');
                                  } else {
                                    final activeType = _activeSortType;
                                    if (activeType == 'firewood') {
                                      _playAudio(
                                          'audio/themes/avurudu_sort_prompt.mp3');
                                    } else if (activeType == 'brick') {
                                      _playAudio(
                                          'audio/themes/avurudu_sort_wood_done.mp3');
                                    } else if (activeType == 'milk') {
                                      _playAudio(
                                          'audio/themes/avurudu_sort_bricks_done.mp3');
                                    } else if (activeType == 'matchbox') {
                                      _playAudio(
                                          'audio/themes/avurudu_sort_milk_done.mp3');
                                    }
                                  }
                                },
                                child: Image(
                                    image: AppAssets.image(
                                        'assets/images/items_and_objects/fairy_guide.png'),
                                    height: 58,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Text(
                                        '🧚',
                                        style: TextStyle(fontSize: 40)))),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: _showError
                                      ? const Color(0xFFFFEBEE)
                                      : _isCompleted
                                          ? const Color(0xFFE8F5E9)
                                          : Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                    bottomLeft: Radius.circular(16),
                                  ),
                                  border: Border.all(
                                    color: _showError
                                        ? Colors.red.shade300
                                        : _isCompleted
                                            ? Colors.green.shade300
                                            : Colors.orange.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  _speechText,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[850]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFF5D1010),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // ── Baskets & Items Layout ──────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      children: [
                        // Top row of baskets: Firewood (left) & Brick (right)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildBasketWrapper(
                                0,
                                'firewood',
                                ThemeLocalizer.translate(
                                    'hearth_basket_firewood',
                                    'දර කූඩය (Firewood)'),
                                '🪵',
                                'firewood'),
                            _buildBasketWrapper(
                                1,
                                'brick',
                                ThemeLocalizer.translate('hearth_basket_brick',
                                    'ගඩොල් කූඩය (Bricks)'),
                                '🧱',
                                'brick'),
                          ],
                        ),

                        // Center Pile for Unsorted Items
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 14),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.12),
                                  Colors.white.withValues(alpha: 0.04),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Positioned(
                                  top: 8,
                                  child: SizedBox.shrink(),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 32, 10, 10),
                                  child: _sortedItemIds.length == _unsortedItems.length
                                      ? Center(
                                          child: Text(
                                            ThemeLocalizer.translate(
                                                'hearth_all_sorted',
                                                '🎉 ඔක්කොම වර්ග කර අවසන්!'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                      : GridView.builder(
                                          itemCount: _unsortedItems.length,
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 4,
                                            childAspectRatio: 0.82,
                                            crossAxisSpacing: 10,
                                            mainAxisSpacing: 10,
                                          ),
                                          itemBuilder: (context, idx) {
                                            final item = _unsortedItems[idx];
                                            if (_sortedItemIds.contains(item['id'])) {
                                              return const SizedBox(width: 95, height: 110);
                                            }
                                            final isSelected =
                                                _selectedItemId == item['id'];
                                            final bool isCorrect = item['type'] == _activeSortType;
                                            final bool isBlocked = _isNarrating && !isCorrect;
                                            return IgnorePointer(
                                              ignoring: isBlocked,
                                              child: Opacity(
                                                opacity: isBlocked ? 0.35 : 1.0,
                                                child: _buildDraggableItem(
                                                    item, isSelected),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Bottom row of baskets: Milk (left) & Matchbox (right)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildBasketWrapper(
                                2,
                                'milk',
                                ThemeLocalizer.translate(
                                    'hearth_basket_milk', 'කිරි කූඩය (Milk)'),
                                '🥛',
                                'milk'),
                            _buildBasketWrapper(
                                3,
                                'matchbox',
                                ThemeLocalizer.translate('hearth_basket_match',
                                    'ගිනිපෙට්ටි කූඩය (Match)'),
                                '📦',
                                'matchbox'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Action / Success Panel ─────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: _isCompleted
                      ? const SizedBox(height: 52)
                      : const SizedBox(height: 52), // Placeholder spacer
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: AvuruduNarrationLock(locked: _isNarrating),
          ),
        ],
      ),
    );
  }

  Widget _buildBasketWrapper(
    int index,
    String type,
    String label,
    String itemEmoji,
    String basketType,
  ) {
    final int current = _basketCounts[type] ?? 0;
    final int target = _basketTargets[type] ?? 0;

        final bool isCorrectBasket = basketType == _activeSortType;
    final bool isBlocked = _isNarrating && !isCorrectBasket;

    return IgnorePointer(
      ignoring: isBlocked,
      child: DragTarget<Map<String, dynamic>>(
      key: _basketKeys[basketType],
      onWillAcceptWithDetails: (details) => true,
      onAcceptWithDetails: (details) {
        final item = details.data;
        final selectedType = item['type'] as String;
        final activeType = _activeSortType;

        if (selectedType != activeType) {
          String wrongMsg = '';
          if (activeType == 'firewood') {
            wrongMsg = ThemeLocalizer.translate(
                'hearth_sort_firewood_first', '❌ මුලින්ම දර ලී ටික වර්ග කරමු!');
          } else if (activeType == 'brick') {
            wrongMsg = ThemeLocalizer.translate(
                'hearth_sort_brick_now', '🧱 දැන් ගඩොල් ටික වර්ග කරමු!');
          } else if (activeType == 'milk') {
            wrongMsg = ThemeLocalizer.translate(
                'hearth_sort_milk_now', '🥛 දැන් කිරි වීදුරු ටික වර්ග කරමු!');
          } else {
            wrongMsg = ThemeLocalizer.translate(
                'hearth_sort_match_last', '📦 අන්තිමට ගිනිපෙට්ටිය වර්ග කරමු!');
          }
          setState(() {
            _wrongItemId = item['id'] as String;
            _showError = true;
            _errorText = wrongMsg;
          });
          _playAudio('audio/themes/avurudu_sort_wrong.mp3');
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              setState(() {
                _wrongItemId = null;
                _showError = false;
              });
            }
          });
          return;
        }

        if (selectedType == basketType) {
          _handleSortSuccess(item['id'] as String, basketType);
        } else {
          _handleSortFailure(index, item['label'] as String, itemId: item['id'] as String);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        return HearthBasketWidget(
          title: label.split(' ')[0],
          emoji: '🧺',
          itemEmoji: itemEmoji,
          currentCount: current,
          targetCount: target,
          isHovered: isHovered,
          isActiveTarget: basketType == _activeSortType && current < target,
          triggerShake: _shakeTriggerIndex == index,
          onShakeComplete: () {
            setState(() {
              if (_shakeTriggerIndex == index) {
                _shakeTriggerIndex = -1;
              }
            });
          },
          onTap: () => _onBasketTap(index, basketType),
        );
      },
    ),);
  }

  Widget _buildDraggableItem(Map<String, dynamic> item, bool isSelected) {
    final firstActiveItem = _unsortedItems.firstWhere(
      (i) => i['type'] == _activeSortType && !_sortedItemIds.contains(i['id']),
      orElse: () => _unsortedItems.firstWhere((item) => !_sortedItemIds.contains(item['id']), orElse: () => _unsortedItems[0]),
    );
    final isFirstActive = item['id'] == firstActiveItem['id'];

    Widget buildItemContent({required bool withKey}) {
      final isWrong = item['id'] == _wrongItemId;
      return AnimatedContainer(
        key: (isFirstActive && withKey) ? _activeItemKey : null,
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isWrong
              ? Colors.red[50]
              : isSelected
                  ? Colors.amber[100]
                  : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isWrong
                ? Colors.red.shade700
                : isSelected
                    ? Colors.amber.shade700
                    : Colors.orange.shade200,
            width: (isWrong || isSelected) ? 3.0 : 2.5,
          ),
          boxShadow: isWrong
              ? [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  )
                ]
              : isSelected
                  ? [
                      BoxShadow(
                        color: Colors.amber.withValues(alpha: 0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      )
                    ]
                  : [
                      BoxShadow(
                        color: Colors.orange.shade900.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              setState(() {
                if (_selectedItemId == item['id']) {
                  _selectedItemId = null;
                } else {
                  _selectedItemId = item['id'] as String;
                }
              });
            },
            child: Opacity(
              opacity: item['type'] == _activeSortType ? 1.0 : 0.5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  item['type'] == 'matchbox'
                      ? const CuteMatchboxGraphic(size: 45)
                      : Text(
                          item['emoji'] as String,
                          style: const TextStyle(fontSize: 36),
                        ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Draggable<Map<String, dynamic>>(
      data: item,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.8,
          child: SizedBox(
            width: 95,
            height: 110,
            child: buildItemContent(withKey: false),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.2,
        child: buildItemContent(withKey: false),
      ),
      child: buildItemContent(withKey: true),
    );
  }
}

// 🧺 Self-contained Basket Widget with internal animations
class HearthBasketWidget extends StatefulWidget {
  final String title;
  final String emoji;
  final String itemEmoji;
  final int currentCount;
  final int targetCount;
  final bool isHovered;
  final bool isActiveTarget;
  final bool triggerShake;
  final VoidCallback onShakeComplete;
  final VoidCallback onTap;

  const HearthBasketWidget({
    super.key,
    required this.title,
    required this.emoji,
    required this.itemEmoji,
    required this.currentCount,
    required this.targetCount,
    required this.isHovered,
    required this.isActiveTarget,
    required this.triggerShake,
    required this.onShakeComplete,
    required this.onTap,
  });

  @override
  State<HearthBasketWidget> createState() => _HearthBasketWidgetState();
}

class _HearthBasketWidgetState extends State<HearthBasketWidget>
    with TickerProviderStateMixin {
  late AnimationController _bounceCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _bounceAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _shakeCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onShakeComplete();
      }
    });
  }

  @override
  void didUpdateWidget(covariant HearthBasketWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentCount > oldWidget.currentCount) {
      _bounceCtrl.forward(from: 0);
    }
    if (widget.triggerShake && !oldWidget.triggerShake) {
      _shakeCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _shakeCtrl.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDone = widget.currentCount >= widget.targetCount;
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceCtrl, _shakeCtrl]),
      builder: (context, child) {
        double currentScale = _bounceAnim.value;
        if (widget.isHovered) {
          currentScale *= 1.15;
        }

        return Transform.translate(
          offset: Offset(_shakeCtrl.isAnimating ? _shakeAnim.value : 0, 0),
          child: Transform.scale(
            scale: currentScale,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: size.width * 0.44,
          height: 98,
          decoration: BoxDecoration(
            gradient: isDone
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.green.shade50.withValues(alpha: 0.95),
                      Colors.teal.shade50.withValues(alpha: 0.9),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.amber.shade50.withValues(alpha: 0.95),
                      Colors.orange.shade50.withValues(alpha: 0.9),
                    ],
                  ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDone
                  ? Colors.greenAccent.shade700
                  : (widget.isHovered
                      ? Colors.amber.shade700
                      : Colors.brown.shade300),
              width: isDone || widget.isHovered ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Stack(
            children: [
              if (widget.isActiveTarget)
                const Positioned.fill(
                  child: Center(child: AvuruduNextTargetHint(size: 95)),
                ),

              // Large centered emoji filling the box
              Positioned.fill(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Opacity(
                      opacity: isDone ? 1.0 : (widget.isActiveTarget ? 0.95 : 0.65),
                      child: widget.itemEmoji == '📦'
                          ? const CuteMatchboxGraphic(size: 65)
                          : Text(
                              widget.itemEmoji,
                              style: const TextStyle(
                                fontSize: 52,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              // Miniature items floating inside the basket
              Positioned(
                bottom: 8,
                left: 10,
                right: 10,
                child: Wrap(
                  spacing: 3,
                  runSpacing: 2,
                  alignment: WrapAlignment.center,
                  children: List.generate(
                    widget.currentCount,
                    (_) => widget.itemEmoji == '📦'
                        ? const CuteMatchboxGraphic(size: 20)
                        : Text(
                            widget.itemEmoji,
                            style: const TextStyle(fontSize: 14),
                          ),
                  ),
                ),
              ),

              // Done checkmark
              if (isDone)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


// 📦 Cute Custom Matchbox Graphic Widget
class CuteMatchboxGraphic extends StatelessWidget {
  final double size;

  const CuteMatchboxGraphic({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.7,
      decoration: BoxDecoration(
        color: const Color(0xFFFFD166), // Cute Yellow matchbox body
        borderRadius: BorderRadius.circular(size * 0.12),
        border: Border.all(color: const Color(0xFFE85D04), width: size * 0.05),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Side strike strip (dark brown)
          Positioned(
            left: 0,
            right: 0,
            bottom: size * 0.05,
            height: size * 0.12,
            child: Container(
              color: const Color(0xFF624765), // Brown friction strip
            ),
          ),
          // Matchstick drawing/icon in the center
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Matchstick shaft (wood)
                Container(
                  width: size * 0.42,
                  height: size * 0.06,
                  color: const Color(0xFFFFE3B3),
                ),
                // Matchstick head (red)
                Container(
                  width: size * 0.12,
                  height: size * 0.12,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
