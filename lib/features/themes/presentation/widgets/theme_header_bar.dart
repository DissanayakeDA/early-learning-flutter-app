import 'package:flutter/material.dart';
import 'avurudu_teacher_guide_overlay.dart';

/// A custom header for the Themes section, styled to match the
/// Little Explorer (පුංචි ගවේෂකයා) header style.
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back Button
          Center(
            child: Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.only(left: 12),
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
                  splashRadius: 22,
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: title.isEmpty
                  ? const SizedBox.shrink()
                  : (AvuruduTeacherGuideConfig.showActivityNames
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 9),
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
                              const Text('🍃', style: TextStyle(fontSize: 15)),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text('🍃', style: TextStyle(fontSize: 15)),
                            ],
                          ),
                        )
                      : Container(
                          width: 56,
                          height: 42,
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
                          child: const Text(
                            '🍃',
                            style: TextStyle(fontSize: 18),
                          ),
                        )),
            ),
          ),
          // Actions or Placeholder to balance center alignment
          if (actions != null && actions!.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: actions!,
            )
          else
            const SizedBox(width: 42 + 12),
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
      child: Container(
        height: preferredSize.height,
        alignment: Alignment.center,
        child: ThemeHeaderBar(
          title: title,
          themeColor: themeColor,
          onBack: onBack,
          actions: actions,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}
