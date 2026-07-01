import 'package:flutter/material.dart';

import 'math_theme.dart';
import '../../../core/assets/app_assets.dart';

class MascotGuide extends StatefulWidget {
  const MascotGuide({
    required this.text,
    this.imageAsset,
    this.onSoundTap,
    this.maxWidth = 380,
    super.key,
  });

  final String text;
  final String? imageAsset;

  /// When provided, shows a small green sound button on the speech bubble
  /// so the child can replay the instruction as audio.
  final VoidCallback? onSoundTap;

  /// Maximum width of the mascot + speech bubble row. Increase this to let
  /// longer instructions fit on a single line.
  final double maxWidth;

  @override
  State<MascotGuide> createState() => _MascotGuideState();
}

class _MascotGuideState extends State<MascotGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth),
        child: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: AnimatedBuilder(
            animation: _floatAnim,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _floatAnim.value),
              child: child,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.imageAsset != null) ...[
                  Image(image: AppAssets.image(
                    widget.imageAsset!),
                    width: 132,
                    height: 132,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: EdgeInsets.fromLTRB(
                            14, 10, widget.onSoundTap != null ? 34 : 14, 10),
                        decoration: BoxDecoration(
                          color: kMathCream,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(18),
                            bottomRight: Radius.circular(18),
                            bottomLeft: Radius.circular(18),
                          ),
                          border: Border.all(color: kMathPinkBorder, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          widget.text,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: kMathBrownText,
                            height: 1.35,
                          ),
                        ),
                      ),
                      if (widget.onSoundTap != null)
                        Positioned(
                          right: -8,
                          top: -8,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: widget.onSoundTap,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: mathGreenCircleDecoration(),
                                child: const Icon(Icons.volume_up_rounded,
                                    color: Colors.white, size: 18),
                              ),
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
      ),
    );
  }
}
