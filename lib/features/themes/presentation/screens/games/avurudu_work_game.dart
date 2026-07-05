import '../../widgets/theme_header_bar.dart';
import '../../widgets/avurudu_teacher_guide_overlay.dart';
import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/core/localization/theme_localizer.dart';
import 'package:flutter/services.dart';
import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import '../avurudu_node_painters.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/assets/app_assets.dart';

// 🔗 Matching Game (යා කරන්න) — Match Left New Year Items to Right Destinations
class AvuruduWorkGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const AvuruduWorkGame(
      {super.key, required this.activity, required this.module});

  @override
  State<AvuruduWorkGame> createState() => _AvuruduWorkGameState();
}

class _AvuruduWorkGameState extends State<AvuruduWorkGame>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isCompleted = false;
  bool _isNarrating = false;
  int _narrationToken = 0;

  Future<void> _playAudio(String path) async {
    final token = ++_narrationToken;
    if (mounted) setState(() => _isNarrating = true);
    try {
      await _audioPlayer.stop();
      if (ThemeSounds.isEnglish) {
        await ThemeSounds.play(path, text: _speechText);
        _unlockNarration(token);
        return;
      }
      final resolvedPath = ThemeSounds.getLocalizedPath(path);
      final actualPath = resolvedPath == 'audio/themes/avurudu_work_wrong.mp3'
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

  // Left Draggable Items
  final List<Map<String, dynamic>> _leftItems = [
    {'id': 'pencil', 'emoji': '✏️', 'label': 'පැන්සල', 'desc': 'වැඩ ඇල්ලීමට'},
    {'id': 'coin', 'emoji': '🪙', 'label': 'කාසිය', 'desc': 'ගනුදෙනු කිරීමට'},
    {
      'id': 'kiribath',
      'emoji': '🍚',
      'label': 'කිරිබත්',
      'desc': 'ආහාර අනුභවයට'
    },
  ];

  // Right Targets
  final List<Map<String, dynamic>> _rightItems = [
    {'id': 'book', 'emoji': '📓', 'matchId': 'pencil', 'label': 'පොත'},
    {
      'id': 'money_bag',
      'emoji': '💰',
      'matchId': 'coin',
      'label': 'මුදල් පසුම්බිය'
    },
    {'id': 'plate', 'emoji': '🍽️', 'matchId': 'kiribath', 'label': 'පිඟාන'},
  ];

  late List<Map<String, dynamic>> _shuffledLeft;
  late List<Map<String, dynamic>> _shuffledRight;

  // Track matched items: maps leftItemId -> rightTargetId
  final Map<String, String> _matches = {};

  // Only the first unmatched left item (in original list order) is
  // draggable at a time; the rest stay locked until it's their turn.
  String? get _nextLeftId {
    for (final item in _leftItems) {
      final id = item['id'] as String;
      if (!_matches.containsKey(id)) return id;
    }
    return null;
  }

  bool _showError = false;
  String _errorMsg = '';
  String? _wrongTargetId;

  late AnimationController _brainCtrl;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    // Shuffle columns independently to make it a puzzle
    _shuffledLeft = List.from(_leftItems)..shuffle();
    _shuffledRight = List.from(_rightItems)..shuffle();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAvuruduTeacherGuide(
        context,
        action: AvuruduGuideAction.drag,
        start: const Alignment(-0.55, -0.05),
        end: const Alignment(0.55, -0.05),
        targets: const [
          Alignment(-0.55, -0.05),
          Alignment(0.55, -0.05),
        ],
      );
      _playAudio('audio/themes/avurudu_work_prompt.mp3');
    });

    _brainCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7)
        .animate(CurvedAnimation(parent: _brainCtrl, curve: Curves.easeInOut));

    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _successAnim =
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _brainCtrl.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _audioPlayer.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _onMatchSuccess(String leftId, String rightId) {
    setState(() {
      _matches[leftId] = rightId;
      _showError = false;
    });

    final allMatched = _matches.length == _leftItems.length;

    if (allMatched) {
      _playAudio('audio/themes/avurudu_work_completed.mp3');
      _waitForAudioOrTimeout(fallbackSeconds: 10).then((_) {
        if (mounted) {
          setState(() {
            _isCompleted = true;
            widget.activity.isCompleted = true;
          });
          _successCtrl.forward();

          // Automatically navigate to Stage 2 UI (Completion Screen)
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
    } else {
      _successCtrl.forward(from: 0);
    }
  }

  void _onMatchFail(String targetId, String itemLabel) {
    setState(() {
      _showError = true;
      _wrongTargetId = targetId;
      _errorMsg = ThemeLocalizer.translate(
          'work_wrong', '❌ අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!');
    });
    HapticFeedback.mediumImpact();
    _shakeCtrl.forward(from: 0);
    _playAudio('audio/themes/avurudu_work_wrong.mp3');
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _showError = false;
          _wrongTargetId = null;
        });
      }
    });
  }

  String _localizedLabel(String label) {
    switch (label) {
      case 'පැන්සල':
        return ThemeLocalizer.translate('work_label_pencil', label);
      case 'කාසිය':
        return ThemeLocalizer.translate('work_label_coin', label);
      case 'කිරිබත්':
        return ThemeLocalizer.translate('work_label_kiribath', label);
      case 'පොත':
        return ThemeLocalizer.translate('work_label_book', label);
      case 'මුදල් පසුම්බිය':
        return ThemeLocalizer.translate('work_label_wallet', label);
      case 'පිඟාන':
        return ThemeLocalizer.translate('work_label_plate', label);
    }
    return label;
  }

  String _localizedDesc(String desc) {
    switch (desc) {
      case 'වැඩ ඇල්ලීමට':
        return ThemeLocalizer.translate('work_desc_pencil', desc);
      case 'ගනුදෙනු කිරීමට':
        return ThemeLocalizer.translate('work_desc_coin', desc);
      case 'ආහාර අනුභවයට':
        return ThemeLocalizer.translate('work_desc_kiribath', desc);
    }
    return desc;
  }

  String get _speechText {
    if (_isCompleted)
      return ThemeLocalizer.translate('work_completed',
          '🎉 පුදුමයි! ඔක්කොම හරි! වැඩ ඇල්ලීම, ගනුදෙනු කිරීම සහ ආහාර ගැනීම චාරිත්‍ර ඔයා ගැලපුවා!');
    if (_showError) return _errorMsg;

    final remaining = _leftItems.length - _matches.length;
    if (remaining == 3)
      return ThemeLocalizer.translate('work_rem3',
          '🔗 වම් පැත්තේ තියෙන චාරිත්‍ර අයිතම දකුණු පැත්තේ ගැලපෙන රූපයට ඇදලා දාන්නකෝ (යා කරන්න)!');
    if (remaining == 2)
      return ThemeLocalizer.translate(
          'work_rem2', '✨ විශිෂ්ටයි! තව රූප දෙකක් ගලපන්න තියෙනවා!');
    if (remaining == 1)
      return ThemeLocalizer.translate(
          'work_rem1', '⭐ නියමයි! අන්තිම රූපයත් ගලපලා බලමු!');
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: const Color(0xFFE85D04),
        actions: [
          IconButton(
            onPressed: () => _playAudio('audio/themes/avurudu_work_prompt.mp3'),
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
            child: CustomPaint(
              painter: const AvuruduGardenPainter(
                skyTopColor: Color(0xFF81D4FA),
                skyMidColor: Color(0xFFE1F5FE),
                skyBotColor: Color(0xFFFFF9C4),
                backHillTopColor: Color(0xFFAED581),
                foreHillTopColor: Color(0xFFC5E1A5),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ── Top Title Hint ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    ThemeLocalizer.translate('work_match_hint',
                        '🤝 චාරිත්‍ර අයිතම ගැලපෙන තැනට යා කරමු!'),
                    style: TextStyle(
                      color: const Color(0xFF0D47A1),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // ── Column Pairs (Matching Game board) ────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // Left Column (Draggables)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _shuffledLeft.map((item) {
                              final id = item['id'] as String;
                              final isMatched = _matches.containsKey(id);
                              final isNextHint =
                                  !isMatched && id == _nextLeftId;
                              final isLocked = !isMatched && !isNextHint;

                              final cardContent = Container(
                                height: size.height * 0.18,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: isMatched
                                      ? Colors.white.withValues(alpha: 0.35)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isMatched
                                        ? Colors.green.shade600
                                            .withValues(alpha: 0.5)
                                        : Colors.orange.shade300,
                                    width: 3.0,
                                  ),
                                  boxShadow: isMatched
                                      ? []
                                      : [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.05),
                                            blurRadius: 6,
                                            offset: const Offset(0, 3),
                                          )
                                        ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    if (isNextHint)
                                      const AvuruduNextTargetHint(),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Opacity(
                                          opacity: isMatched
                                              ? 0.4
                                              : isLocked
                                                  ? 0.4
                                                  : 1.0,
                                          child: Text(item['emoji'] as String,
                                              style: const TextStyle(
                                                  fontSize: 50)),
                                        ),
                                        if (AvuruduTeacherGuideConfig
                                            .showActivityText) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            _localizedLabel(
                                                item['label'] as String),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: isMatched
                                                  ? Colors.white60
                                                  : Colors.brown[900],
                                            ),
                                          ),
                                          Text(
                                            _localizedDesc(
                                                item['desc'] as String),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isMatched
                                                  ? Colors.white38
                                                  : Colors.brown[500],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              );

                              if (isMatched || isLocked) {
                                return cardContent;
                              }

                              // Wrap in Draggable if not matched
                              return Draggable<String>(
                                data: id,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: Container(
                                    width: 120,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                          color: Colors.orange.shade300,
                                          width: 3.0),
                                      boxShadow: [
                                        BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.05),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4))
                                      ],
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(item['emoji'] as String,
                                              style: const TextStyle(
                                                  fontSize: 36)),
                                          if (AvuruduTeacherGuideConfig
                                              .showActivityText)
                                            Text(
                                              _localizedLabel(
                                                  item['label'] as String),
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: cardContent,
                                ),
                                child: cardContent,
                              );
                            }).toList(),
                          ),
                        ),

                        // Gap/Spacer
                        const SizedBox(width: 24),

                        // Right Column (DragTargets)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _shuffledRight.map((target) {
                              final targetId = target['id'] as String;
                              final matchId = target['matchId'] as String;

                              // Find if any left item has matched with this right target
                              final isTargetMatched =
                                  _matches.values.contains(targetId);

                              // Get the matched left item (if any)
                              final matchedLeftItem = isTargetMatched
                                  ? _leftItems.firstWhere((item) =>
                                      _matches[item['id']] == targetId)
                                  : null;

                              return DragTarget<String>(
                                onWillAccept: (data) => !isTargetMatched,
                                onAccept: (data) {
                                  if (data == matchId) {
                                    _onMatchSuccess(data, targetId);
                                  } else {
                                    _onMatchFail(
                                        targetId, target['label'] as String);
                                  }
                                },
                                builder:
                                    (context, candidateData, rejectedData) {
                                  final isHovering = candidateData.isNotEmpty;
                                  final isWrongHover =
                                      candidateData.isNotEmpty &&
                                          candidateData.first != matchId;
                                  final isWrongFlash =
                                      _wrongTargetId == targetId;

                                  return AnimatedBuilder(
                                    animation: _shakeAnim,
                                    builder: (context, child) =>
                                        Transform.translate(
                                      offset: Offset(
                                          isWrongFlash ? _shakeAnim.value : 0,
                                          0),
                                      child: child,
                                    ),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      height: size.height * 0.18,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: isTargetMatched
                                            ? Colors.green.shade50
                                                .withValues(alpha: 0.9)
                                            : isWrongHover || isWrongFlash
                                                ? Colors.redAccent
                                                    .withValues(alpha: 0.16)
                                                : isHovering
                                                    ? Colors.white
                                                        .withValues(alpha: 0.85)
                                                    : Colors.white.withValues(
                                                        alpha: 0.65),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isTargetMatched
                                              ? Colors.green.shade600
                                              : isWrongHover || isWrongFlash
                                                  ? Colors.redAccent
                                                  : isHovering
                                                      ? Colors.orange.shade400
                                                      : Colors.orange.shade200,
                                          width: isHovering ||
                                                  isTargetMatched ||
                                                  isWrongFlash
                                              ? 3.0
                                              : 2.0,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (isTargetMatched &&
                                              matchedLeftItem != null) ...[
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                    matchedLeftItem['emoji']
                                                        as String,
                                                    style: const TextStyle(
                                                        fontSize: 32)),
                                                const SizedBox(width: 4),
                                                Icon(Icons.link_rounded,
                                                    color:
                                                        Colors.green.shade900,
                                                    size: 24),
                                                const SizedBox(width: 4),
                                                Text(target['emoji'] as String,
                                                    style: const TextStyle(
                                                        fontSize: 32)),
                                              ],
                                            ),
                                            if (AvuruduTeacherGuideConfig
                                                .showActivityText) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                ThemeLocalizer.translate(
                                                        'work_matched',
                                                        '{item} ගැලපුණා! 🎉')
                                                    .replaceFirst(
                                                        '{item}',
                                                        _localizedLabel(
                                                            target['label']
                                                                as String)),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.green.shade900,
                                                ),
                                              ),
                                            ],
                                          ] else ...[
                                            Text(target['emoji'] as String,
                                                style: const TextStyle(
                                                    fontSize: 50)),
                                            if (AvuruduTeacherGuideConfig
                                                .showActivityText) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                _localizedLabel(
                                                    target['label'] as String),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0D47A1),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Brain + Speech Mascot ──────────────────────────────
                if (AvuruduTeacherGuideConfig.showLegacySpeechBubble)
                  AnimatedBuilder(
                    animation: _brainAnim,
                    builder: (_, child) => Transform.translate(
                        offset: Offset(0, _brainAnim.value), child: child),
                    child: AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(
                          offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                          child: child),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.orange.shade200, width: 1.5),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(children: [
                            GestureDetector(
                              onTap: () {
                                if (_isCompleted) {
                                  _playAudio(
                                      'audio/themes/avurudu_work_completed.mp3');
                                } else {
                                  _playAudio(
                                      'audio/themes/avurudu_work_prompt.mp3');
                                }
                              },
                              child: Image(
                                  image: AppAssets.image(
                                      'assets/images/items_and_objects/fairy_guide.png'),
                                  height: 62,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('🧚',
                                      style: TextStyle(fontSize: 40))),
                            ),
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
                                        ? Colors.red.shade200
                                        : _isCompleted
                                            ? Colors.green.shade300
                                            : Colors.amber.shade300,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  _speechText,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : const Color(0xFFE65100),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),

                // ── Completion Next Button ────────────────────────────
                if (_isCompleted)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: ScaleTransition(
                      scale: _successAnim,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AvuruduCompletionScreen(
                                completedActivity: widget.activity,
                                module: widget.module,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.star_rounded, size: 24),
                          label: AvuruduTeacherGuideConfig.showActivityText
                              ? Text(
                                  ThemeLocalizer.translate(
                                      'great_next', 'නියමයි! ඊළඟට යමු 🎉'),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                )
                              : const SizedBox.shrink(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[500],
                            foregroundColor: const Color(0xFF1E261A),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ),
                    ),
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
}
