import 'package:flutter/material.dart';

/// Round colored back button used in the Little Explorer header bars.
class ExplorerBackButton extends StatelessWidget {
  const ExplorerBackButton({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 42,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          splashRadius: 22,
          icon: const Icon(Icons.arrow_back_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// Pill-shaped title badge with little decorations on either side, used as
/// the AppBar title on the Little Explorer screens.
class ExplorerTitlePill extends StatelessWidget {
  const ExplorerTitlePill({
    required this.text,
    required this.color,
    this.decoration = '🌿',
    super.key,
  });

  final String text;
  final Color color;
  final String decoration;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(decoration, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(decoration, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}
