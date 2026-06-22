import 'package:flutter/material.dart';
import '../../core/localization/tr.dart';

class ParentTaskScreen extends StatelessWidget {
  const ParentTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'දෙමාපිය කාර්යය', ta: 'பெற்றோர் பணி', en: 'Parent Task'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tr(context, 'දෙමාපිය කාර්යය තිරය.', ta: 'பெற்றோர் பணித் திரை.', en: 'Parent task screen placeholder.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
