import 'package:flutter/material.dart';

class ParentTaskScreen extends StatelessWidget {
  const ParentTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('දෙමාපිය කාර්යය')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Parent task screen placeholder.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
