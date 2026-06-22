import 'package:flutter/material.dart';
import '../../core/localization/tr.dart';

class AudioStoryActivityScreen extends StatelessWidget {
  const AudioStoryActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'ශ්‍රව්‍ය කතාව', ta: 'ஒலி கதை', en: 'Audio Story'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            tr(context, 'ශ්‍රව්‍ය කතන්දර ක්‍රියාකාරකම් තිරය.', ta: 'ஒலி கதை செயல்பாடு திரை.', en: 'Audio story activity screen placeholder.'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
