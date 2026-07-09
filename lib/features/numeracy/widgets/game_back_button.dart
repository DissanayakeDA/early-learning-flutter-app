import 'package:flutter/material.dart';

import 'math_dub.dart';
import 'math_theme.dart';

class GameBackButton extends StatelessWidget {
  const GameBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () { MathDub.stop(); Navigator.of(context).pop(); },
            child: Container(
              width: 52,
              height: 52,
              decoration: mathGreenCircleDecoration(),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 26),
            ),
          ),
        ),
      ),
    );
  }
}
