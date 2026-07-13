import 'package:flutter/material.dart';
import 'avurudu_teacher_guide_overlay.dart';

/// A custom header for the Themes section, styled to match the
/// Little Explorer (පුංචි ගවේෂකයා) header style.
/// Fully responsive — sizes scale with the screen width and text scale factor.
class ThemeHeaderBar extends StatelessWidget {
  final String title;
  final Color themeColor;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const ThemeHeaderBar({
    required this.title,
    required this.themeColor,
    this.onBack,
    this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenW = mq.size.width;
    final textScale = mq.textScaler.scale(1.0);

    // Scale button size with screen width (capped for tablets)
    final btnSize = (screenW * 0.10).clamp(36.0, 52.0);
    final iconSize = (btnSize * 0.45).clamp(16.0, 24.0);
    // Title font scales with screen but stays readable
    final titleFontSize = (screenW * 0.034 / textScale).clamp(11.0, 16.0);
    final leafFontSize = (screenW * 0.035 / textScale).clamp(12.0, 18.0);
    final hPad = (screenW * 0.035).clamp(10.0, 20.0);
    final vPad = (mq.size.height * 0.008).clamp(6.0, 12.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad * 0.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Back Button ──────────────────────────────────────────────────
          Container(
            width: btnSize,
            height: btnSize,
            margin: EdgeInsets.only(left: hPad * 0.4),
            decoration: BoxDecoration(
              color: themeColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: themeColor.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: IconButton(
                padding: EdgeInsets.zero,
                splashRadius: btnSize * 0.48,
                icon: Icon(Icons.arrow_back_rounded,
                    color: Colors.white, size: iconSize),
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          SizedBox(width: hPad * 0.6),

          // ── Title Banner ─────────────────────────────────────────────────
          Expanded(
            child: Center(
              child: title.isEmpty
                  ? const SizedBox.shrink()
                  : (AvuruduTeacherGuideConfig.showActivityNames
                      ? Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: hPad, vertical: vPad),
                          decoration: BoxDecoration(
                            color: themeColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: themeColor.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🍃',
                                  style: TextStyle(fontSize: leafFontSize)),
                              SizedBox(width: hPad * 0.35),
                              Flexible(
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: titleFontSize,
                                  ),
                                ),
                              ),
                              SizedBox(width: hPad * 0.35),
                              Text('🍃',
                                  style: TextStyle(fontSize: leafFontSize)),
                            ],
                          ),
                        )
                      : Container(
                          width: btnSize * 1.1,
                          height: btnSize,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: themeColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: themeColor.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            '🍃',
                            style: TextStyle(fontSize: leafFontSize),
                          ),
                        )),
            ),
          ),

          // ── Actions or balancing placeholder ─────────────────────────────
          if (actions != null && actions!.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actions!,
            )
          else
            SizedBox(width: btnSize + hPad * 0.6),
        ],
      ),
    );
  }
}

class ThemeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color themeColor;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const ThemeAppBar({
    required this.title,
    required this.themeColor,
    this.onBack,
    this.actions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: preferredSize.height,
        child: Align(
          alignment: Alignment.center,
          child: ThemeHeaderBar(
            title: title,
            themeColor: themeColor,
            onBack: onBack,
            actions: actions,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize {
    // Height scales responsively but the PreferredSizeWidget needs a fixed
    // value at construction time; we use a safe default that covers most screens.
    return const Size.fromHeight(66);
  }
}
