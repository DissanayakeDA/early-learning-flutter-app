import 'package:flutter/material.dart';

class AudioStoryActivityScreen extends StatelessWidget {
  const AudioStoryActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ශ්‍රව්‍ය කතාව')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Audio story activity screen placeholder.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
