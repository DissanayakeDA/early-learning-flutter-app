import 'package:flutter/material.dart';

class FlutterActivityScreen extends StatelessWidget {
  const FlutterActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ActivityPlaceholderScaffold(
      title: 'සිංහල ක්‍රියාකාරකම',
      message: 'Flutter native activity screen placeholder.',
    );
  }
}

class _ActivityPlaceholderScaffold extends StatelessWidget {
  const _ActivityPlaceholderScaffold({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
