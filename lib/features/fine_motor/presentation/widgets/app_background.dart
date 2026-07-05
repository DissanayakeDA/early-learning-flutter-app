import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../../../core/assets/app_assets.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: AppAssets.image(
          Assets.uiBackground),
          fit: BoxFit.cover,
        ),
        child,
      ],
    );
  }
}
