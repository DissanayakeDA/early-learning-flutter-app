import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'share_toy_story_scene.dart';

class FeelingsHomeScreen extends StatefulWidget {
  const FeelingsHomeScreen({super.key});

  @override
  State<FeelingsHomeScreen> createState() => _FeelingsHomeScreenState();
}

class _FeelingsHomeScreenState extends State<FeelingsHomeScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _startActivity() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ShareToyStoryScene()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: Stack(
        children: [

          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'මගේ හිත සහ යාළුවෝ',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE65100),
                    ),
                  ),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: _startActivity,
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: Column(
                        children: const [
                          Text(
                            '🧸',
                            style: TextStyle(fontSize: 60),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'සෙල්ලම් බඩුව බෙදාගමු',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
