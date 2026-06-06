import 'package:flutter/material.dart';
import 'wooden_button.dart';

class SharedNextButton extends StatelessWidget {
  const SharedNextButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return WoodenButton(
      text: 'ඊළඟට ➜',
      fontSize: 18,
      onTap: onPressed,
    );
  }
}
