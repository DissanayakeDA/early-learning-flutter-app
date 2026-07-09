import 'package:flutter/material.dart';
import '../../core/localization/tr.dart';

class TeacherObservationScreen extends StatelessWidget {
  const TeacherObservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'ගුරු නිරීක්ෂණය', ta: 'ஆசிரியர் அவதானிப்பு', en: 'Teacher Observation'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tr(context, 'ගුරු නිරීක්ෂණ තිරය.', ta: 'ஆசிரியர் அவதானிப்புத் திரை.', en: 'Teacher observation screen placeholder.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
