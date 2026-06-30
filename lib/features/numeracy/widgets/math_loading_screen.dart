import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../core/localization/localized_text.dart';
import 'math_theme.dart';

const _kLoadingMessage = LocalizedText(
  'සූදානම් වෙමින්... 🎈',
  ta: 'தயாராகிறது... 🎈',
  en: 'Getting ready... 🎈',
);

class MathLoadingScreen extends StatefulWidget {
  MathLoadingScreen({
    super.key,
    String? message,
  }) : message = message ?? _kLoadingMessage.current;

  final String message;

  @override
  State<MathLoadingScreen> createState() => _MathLoadingScreenState();
}

class _MathLoadingScreenState extends State<MathLoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Lottie.asset(
          'assets/images/math-func/basic/loading.json',
          height: 120,
        ),
      ),
    );
  }
}
