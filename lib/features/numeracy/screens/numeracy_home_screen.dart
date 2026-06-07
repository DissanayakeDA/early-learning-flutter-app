import 'package:flutter/material.dart';

import '../widgets/wooden_button.dart';
import 'numeracy_age_selection_screen.dart';

class NumeracyHomeScreen extends StatelessWidget {
  const NumeracyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF43C6AC), Color(0xFFF8FFAE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔢', style: TextStyle(fontSize: 90)),
                const SizedBox(height: 32),
                WoodenButton(
                  text: 'අංක සෙල්ලම් පිටිය',
                  fontSize: 28,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NumeracyAgeSelectionScreen(),
                    ),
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
