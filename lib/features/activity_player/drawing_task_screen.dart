import 'package:flutter/material.dart';
import '../../core/localization/tr.dart';

class DrawingTaskScreen extends StatelessWidget {
  const DrawingTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'ඇඳීමේ කාර්යය', ta: 'வரைதல் பணி', en: 'Drawing Task'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tr(context, 'ඇඳීමේ කාර්යය තිරය.', ta: 'வரைதல் பணித் திரை.', en: 'Drawing task screen placeholder.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
