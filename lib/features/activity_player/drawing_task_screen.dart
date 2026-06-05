import 'package:flutter/material.dart';

class DrawingTaskScreen extends StatelessWidget {
  const DrawingTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ඇඳීමේ කාර්යය')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Drawing task screen placeholder.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
