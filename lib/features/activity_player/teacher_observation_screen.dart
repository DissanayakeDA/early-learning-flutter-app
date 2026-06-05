import 'package:flutter/material.dart';

class TeacherObservationScreen extends StatelessWidget {
  const TeacherObservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ගුරු නිරීක්ෂණය')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Teacher observation screen placeholder.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
