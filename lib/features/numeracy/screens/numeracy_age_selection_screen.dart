import 'dart:ui';
import 'package:flutter/material.dart';

import '../widgets/wooden_button.dart';
import 'numeracy_level_list_screen.dart';
import 'age_45_zone_list_screen.dart';

class NumeracyAgeSelectionScreen extends StatelessWidget {
  const NumeracyAgeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/math-func/childs.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildTitle(),
                        const SizedBox(width: 48),
                        _buildAgeButton('අවුරුදු 3-4', context, true),
                        const SizedBox(width: 24),
                        _buildAgeButton('අවුරුදු 4-5', context, false),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'වයස තෝරන්න',
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        shadows: [
          Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
          Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 0)),
        ],
      ),
    );
  }

  Widget _buildAgeButton(String title, BuildContext context, bool isAge34) {
    return WoodenButton(
      text: title,
      fontSize: 22,
      onTap: () {
        if (isAge34) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const NumeracyLevelListScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const Age45ZoneListScreen()),
          );
        }
      },
    );
  }
}
