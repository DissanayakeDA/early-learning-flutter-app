import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/assets/app_assets.dart';
import '../../core/localization/localized_text.dart';
import '../../l10n/app_localizations.dart';

/// One selectable animal in the AR Zoo list.
class _Animal {
  const _Animal({
    required this.name,
    required this.imageAsset,
    required this.url,
    required this.colors,
  });

  /// Display name, Sinhala-first with an English translation (Tamil falls back
  /// to Sinhala until authored).
  final LocalizedText name;
  final String imageAsset;

  /// The per-animal WebAR page opened in the device browser.
  final String url;

  /// Gradient used for the tile frame, matching the home-screen tiles.
  final List<Color> colors;
}

/// The AR Zoo landing page. Tapping the home-screen "AR Zoo" tile now lands
/// here — a list of animals — instead of opening the web experience directly.
/// Each animal opens its own WebAR page (`?animal=<name>`) in the external
/// browser, since WebAR needs full camera access.
class ArZooScreen extends StatelessWidget {
  const ArZooScreen({super.key});

  static const List<_Animal> _animals = [
    _Animal(
      name: LocalizedText('කොටියා', ta: 'புலி', en: 'Tiger'),
      imageAsset: 'assets/images/zoo/Tiger.png',
      url: 'https://smartbuds.netlify.app/?animal=tiger',
      colors: [Color(0xFFFFB300), Color(0xFFE65100)],
    ),
    _Animal(
      name: LocalizedText('මෑකෝ', ta: 'மக்காவ் கிளி', en: 'Macaw'),
      imageAsset: 'assets/images/zoo/Macaw.png',
      url: 'https://smartbuds.netlify.app/?animal=macaw',
      colors: [Color(0xFF4DABF7), Color(0xFF1565C0)],
    ),
    _Animal(
      name: LocalizedText('කැන්ගරූ', ta: 'கங்காரு', en: 'Kangaroo'),
      imageAsset: 'assets/images/zoo/Kangaroo.png',
      url: 'https://smartbuds.netlify.app/?animal=kangaroo',
      colors: [Color(0xFF69DB7C), Color(0xFF2B8A3E)],
    ),
  ];

  /// Opens the animal's WebAR page in the device browser. WebAR needs full
  /// camera access, so the external browser is used rather than a WebView.
  Future<void> _openAnimal(BuildContext context, _Animal animal) async {
    final launched = await launchUrl(
      Uri.parse(animal.url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(AppLocalizations.of(context)!.webExperienceUnavailable),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3D6),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Illustrated background (same as the home screen) ────────────
          Image(
            image: AppAssets.image('assets/images/background/main_bg.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),

          // Soft scrim so tiles and text stay readable over the artwork.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.28),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          // ── Foreground content ──────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  _Header(title: l.tileArZooTitle),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: _AnimalGrid(
                        animals: _animals,
                        onTap: (animal) => _openAnimal(context, animal),
                      ),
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

// ─── Header ─────────────────────────────────────────────────────────────────

/// Screen title styled like the Story and Numeracy headers: a round white back
/// button on the left and a centred gradient title pill with a mascot emoji.
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  static const List<Color> _pillColors = [
    Color(0xFF69DB7C),
    Color(0xFF2B8A3E),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Back button in a white circle.
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).maybePop();
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            color: const Color(0xFF2B8A3E),
          ),
        ),
        const SizedBox(width: 10),

        // Centred gradient title pill.
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _pillColors,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: _pillColors.last.withValues(alpha: 0.40),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🦁', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(width: 10),
                    const Text('✨', style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Balances the back button so the pill stays visually centred.
        const SizedBox(width: 48),
      ],
    );
  }
}

// ─── Animal grid ────────────────────────────────────────────────────────────

class _AnimalGrid extends StatelessWidget {
  const _AnimalGrid({required this.animals, required this.onTap});

  final List<_Animal> animals;
  final ValueChanged<_Animal> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 16) / 2;
        final tileHeight = tileWidth / 0.85;
        final List<Widget> rows = [];
        for (int i = 0; i < animals.length; i += 2) {
          if (i + 1 < animals.length) {
            rows.add(Row(
              children: [
                SizedBox(
                  width: tileWidth,
                  height: tileHeight,
                  child: _AnimalTile(
                    animal: animals[i],
                    delayMs: i * 120,
                    phase: i * 0.5,
                    onTap: () => onTap(animals[i]),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: tileWidth,
                  height: tileHeight,
                  child: _AnimalTile(
                    animal: animals[i + 1],
                    delayMs: (i + 1) * 120,
                    phase: (i + 1) * 0.5,
                    onTap: () => onTap(animals[i + 1]),
                  ),
                ),
              ],
            ));
          } else {
            rows.add(Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: tileWidth,
                height: tileHeight,
                child: _AnimalTile(
                  animal: animals[i],
                  delayMs: i * 120,
                  phase: i * 0.5,
                  onTap: () => onTap(animals[i]),
                ),
              ),
            ));
          }
          if (i + 2 < animals.length || i + 1 == animals.length) {
            rows.add(const SizedBox(height: 16));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

// ─── Animal tile ────────────────────────────────────────────────────────────

/// A chunky, colourful tile that floats gently, scales in on first appearance
/// and squishes when pressed — mirrors the home-screen activity tiles.
class _AnimalTile extends StatefulWidget {
  const _AnimalTile({
    required this.animal,
    required this.delayMs,
    required this.phase,
    required this.onTap,
  });

  final _Animal animal;
  final int delayMs;
  final double phase;
  final VoidCallback onTap;

  @override
  State<_AnimalTile> createState() => _AnimalTileState();
}

class _AnimalTileState extends State<_AnimalTile>
    with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _enter.forward();
    });
  }

  @override
  void dispose() {
    _float.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enter = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);
    final animal = widget.animal;

    return AnimatedBuilder(
      animation: Listenable.merge([_float, _enter]),
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_float.value);
        final dy = math.sin((t + widget.phase) * math.pi * 2) * 4;
        final scale = (_pressed ? 0.93 : 1.0) * enter.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: _enter.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: animal.colors,
            ),
            borderRadius: BorderRadius.circular(24),
            border:
                Border.all(color: Colors.white.withValues(alpha: 0.6), width: 3),
            boxShadow: [
              BoxShadow(
                color: animal.colors.last.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image(
                      image: AppAssets.image(animal.imageAsset),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10, right: 10, bottom: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    animal.name.of(context),
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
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
