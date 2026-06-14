import 'package:flutter/material.dart';
import '../../../models/theme_activity.dart';
import '../../../models/theme_module.dart';
import 'avurudu_completion_screen.dart';
import '../../../../../core/utils/tts_helper.dart';
import '../../../../../core/widgets/highlighted_tts_text.dart';

class EidClothesGame extends StatefulWidget {
  final ThemeActivity activity;
  final ThemeModule module;

  const EidClothesGame({
    super.key,
    required this.activity,
    required this.module,
  });

  @override
  State<EidClothesGame> createState() => _EidClothesGameState();
}

class _EidClothesGameState extends State<EidClothesGame>
    with TickerProviderStateMixin {
  final Set<String> _droppedItems = {};
  bool _showError = false;
  String _errorMsg = '';

  // 3 clothing items to place
  final List<Map<String, dynamic>> _clothingItems = [
    {'id': 'shirt', 'emoji': '👕', 'label': 'කමිසය', 'color': Colors.blue},
    {'id': 'dress', 'emoji': '👗', 'label': 'ගවුම', 'color': Colors.pink},
    {'id': 'shoes', 'emoji': '👟', 'label': 'සපත්තු', 'color': Colors.grey},
  ];

  late AnimationController _brainBounce;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _glowCtrl;

  late Animation<double> _brainAnim;
  late Animation<double> _successAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    TtsHelper.speak(_speechText);

    _brainBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _brainAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _brainBounce, curve: Curves.easeInOut),
    );

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successAnim = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    TtsHelper.stop();
    _brainBounce.dispose();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  bool get _isCompleted => _droppedItems.length == 3;

  void _onItemDropped(String id) {
    if (_isCompleted) return;

    if (_droppedItems.contains(id)) return;

    setState(() {
      _droppedItems.add(id);
      _showError = false;
    });

    if (_isCompleted) {
      TtsHelper.speak(
          '🎉 වාව්! නියමයි! අලුත් ඇඳුම් ලෑස්තියි. දැන් උත්සවයට යන්න පුළුවන්. සුබ රාමසාන් උත්සවයක් වේවා!');
      _successCtrl.forward();
    } else {
      final item = _clothingItems.firstWhere((f) => f['id'] == id);
      TtsHelper.speak(
          'නියමයි! "${item['label']}" තෝරාගත්තා. ඊළඟ ඇඳුමත් තෝරමු!');
    }
  }

  String get _speechText {
    if (_isCompleted) {
      return '🎉 වාව්! නියමයි! අලුත් ඇඳුම් ලෑස්තියි. දැන් උත්සවයට යන්න පුළුවන්. 👕👗🕌';
    }
    if (_showError) return _errorMsg;

    final remaining = 3 - _droppedItems.length;
    if (remaining == 3)
      return '👗 රාමසාන් උත්සවයට අඳින්න ලස්සන අලුත් ඇඳුම් තෝරමු! ඇඳුම් අල්මාරියෙන් ඇදලා දාන්න.';
    return '✨ නියමයි! තව ඇඳුම් $remaining ක් තෝරන්න!';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.indigo.shade900,
      ),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFE8EAF6),
                    Color(0xFFC5CAE9),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.6), width: 1.5),
                      ),
                      child: DragTarget<String>(
                        onWillAccept: (_) => !_isCompleted,
                        onAccept: (data) => _onItemDropped(data),
                        builder: (context, candidateData, rejectedData) {
                          final isHovering = candidateData.isNotEmpty;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: isHovering
                                  ? Colors.indigo.withOpacity(0.06)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: _buildWardrobeScene(size),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Mascot Bubble
                AnimatedBuilder(
                  animation: _brainAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _brainAnim.value),
                    child: child,
                  ),
                  child: AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(_showError ? _shakeAnim.value : 0, 0),
                      child: child,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.indigo.shade100, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => TtsHelper.speak(_speechText),
                              child: Image.asset(
                                'assets/images/fairy_guide.png',
                                height: 58,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text('🧚',
                                    style: TextStyle(fontSize: 40)),
                              ),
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
                                            : Colors.indigo.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: HighlightedTtsText(
                                  text: _speechText,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _showError
                                        ? Colors.red[800]
                                        : _isCompleted
                                            ? Colors.green[800]
                                            : Colors.indigo.shade900,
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
                ),

                // Draggable Tray Panel
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    height: size.height * 0.16,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.6), width: 1.5),
                    ),
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: _isCompleted
                        ? ScaleTransition(
                            scale: _successAnim,
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AvuruduCompletionScreen(
                                        completedActivity: widget.activity,
                                        module: widget.module,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.star_rounded, size: 24),
                                label: const Text(
                                  'නියමයි! ඊළඟට යමු 🎉',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo.shade500,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 6,
                                ),
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _clothingItems.map((item) {
                              final String id = item['id'] as String;
                              final bool isPlaced = _droppedItems.contains(id);

                              if (isPlaced) {
                                return const SizedBox(width: 70);
                              }

                              final Widget itemCard = Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.indigo.shade300, width: 2),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2)),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(item['emoji'] as String,
                                        style: const TextStyle(fontSize: 32)),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['label'] as String,
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigo.shade900),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );

                              return Draggable<String>(
                                data: id,
                                feedback: Material(
                                    color: Colors.transparent, child: itemCard),
                                childWhenDragging:
                                    Opacity(opacity: 0.3, child: itemCard),
                                child: MouseRegion(
                                    cursor: SystemMouseCursors.grab,
                                    child: itemCard),
                              );
                            }).toList(),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWardrobeScene(Size size) {
    final hasShirt = _droppedItems.contains('shirt');
    final hasDress = _droppedItems.contains('dress');
    final hasShoes = _droppedItems.contains('shoes');

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          alignment: Alignment.center,
          children: [
            // Wardrobe or Hanger
            Positioned(
              bottom: h * 0.2,
              child: Container(
                width: w * 0.6,
                height: h * 0.5,
                decoration: BoxDecoration(
                  color: Colors.brown.shade300,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.brown.shade700, width: 4),
                ),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Container(
                      width: w * 0.5,
                      height: 10,
                      margin: const EdgeInsets.only(top: 20),
                      color: Colors.brown.shade800, // hanging rod
                    ),
                  ],
                ),
              ),
            ),

            if (hasShirt)
              Positioned(
                bottom: h * 0.45,
                left: w * 0.35,
                child: const Text('👕', style: TextStyle(fontSize: 60)),
              ),
            if (hasDress)
              Positioned(
                bottom: h * 0.45,
                right: w * 0.35,
                child: const Text('👗', style: TextStyle(fontSize: 60)),
              ),
            if (hasShoes)
              Positioned(
                bottom: h * 0.22,
                child: const Text('👟', style: TextStyle(fontSize: 50)),
              ),

            if (_isCompleted) ...[
              Positioned(
                top: h * 0.1,
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (ctx, _) => Transform.scale(
                    scale: _glowAnim.value,
                    child: const Text('✨', style: TextStyle(fontSize: 60)),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
