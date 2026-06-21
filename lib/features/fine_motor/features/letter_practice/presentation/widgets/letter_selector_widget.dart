import 'package:flutter/material.dart';

import '../../data/models/sinhala_letter_model.dart';

class LetterSelectorWidget extends StatelessWidget {
  const LetterSelectorWidget({
    super.key,
    required this.letters,
    required this.selectedLetterId,
    required this.onLetterSelected,
  });

  final List<SinhalaLetterModel> letters;
  final String selectedLetterId;
  final ValueChanged<String> onLetterSelected;

  @override
  Widget build(BuildContext context) {
    if (letters.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 98,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: letters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final letter = letters[index];
          final selected = letter.id == selectedLetterId;
          final isTamil = letter.char.runes.any(
            (rune) => rune >= 0x0B80 && rune <= 0x0BFF,
          );

          final selectedColor = isTamil
              ? const Color(0xFF7C3AED)
              : const Color(0xFF0D8B6F);

          return _LetterCard(
            letter: letter,
            selected: selected,
            selectedColor: selectedColor,
            onTap: () => onLetterSelected(letter.id),
          );
        },
      ),
    );
  }
}

class _LetterCard extends StatelessWidget {
  const _LetterCard({
    required this.letter,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final SinhalaLetterModel letter;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.0 : 0.96,
      duration: const Duration(milliseconds: 180),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 88,
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? selectedColor
                : Colors.black.withOpacity(0.06),
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? selectedColor.withOpacity(0.26)
                  : Colors.black.withOpacity(0.06),
              blurRadius: selected ? 18 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    letter.char,
                    style: TextStyle(
                      fontSize: 34,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    letter.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? Colors.white.withOpacity(0.95)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

