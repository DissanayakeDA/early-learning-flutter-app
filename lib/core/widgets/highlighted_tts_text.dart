import 'package:flutter/material.dart';
import '../utils/tts_helper.dart';

class HighlightedTtsText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? highlightStyle;
  final TextAlign textAlign;
  final TextOverflow? overflow;
  final int? maxLines;

  const HighlightedTtsText({
    super.key,
    required this.text,
    this.style,
    this.highlightStyle,
    this.textAlign = TextAlign.start,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<int>>(
      valueListenable: TtsHelper.currentWordRange,
      builder: (context, range, child) {
        final start = range[0];
        final end = range[1];

        // Only highlight if this widget contains the exact text currently being spoken
        // and the range is valid.
        if (TtsHelper.currentText != text || start == 0 && end == 0 || end > text.length || start > end) {
          return Text(
            text,
            style: style,
            textAlign: textAlign,
            overflow: overflow,
            maxLines: maxLines,
          );
        }

        // Split text into before, highlighted, and after segments
        final before = text.substring(0, start);
        final highlighted = text.substring(start, end);
        final after = text.substring(end);

        final defaultStyle = style ?? DefaultTextStyle.of(context).style;
        final activeHighlightStyle = highlightStyle ?? defaultStyle.copyWith(
          color: Colors.orange,
          backgroundColor: Colors.orange.withValues(alpha: 0.2),
        );

        return RichText(
          textAlign: textAlign,
          overflow: overflow ?? TextOverflow.clip,
          maxLines: maxLines,
          text: TextSpan(
            style: defaultStyle,
            children: [
              TextSpan(text: before),
              TextSpan(text: highlighted, style: activeHighlightStyle),
              TextSpan(text: after),
            ],
          ),
        );
      },
    );
  }
}
