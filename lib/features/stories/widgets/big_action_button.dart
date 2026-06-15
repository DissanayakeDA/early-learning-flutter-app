import 'package:flutter/material.dart';

/// Large, easy-to-tap rounded button with an optional icon — used for the
/// primary navigation and activity actions on the storybook companion
/// screens.
class BigActionButton extends StatelessWidget {
  const BigActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.color = const Color(0xFF43A047),
    this.outlined = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool outlined;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final foreground = outlined ? color : Colors.white;

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 22),
          decoration: BoxDecoration(
            color: outlined ? Colors.white : color,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color, width: outlined ? 3 : 0),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: outlined ? 0.18 : 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: foreground, size: 24),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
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
