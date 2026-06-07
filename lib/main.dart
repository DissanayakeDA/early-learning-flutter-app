import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'core/config/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Dev backend address. A physical phone can't use `localhost` or the emulator
  // alias `10.0.2.2` — it must reach this PC by its LAN IP. Update this if your
  // computer's Wi-Fi address changes (run `ipconfig`), or remove it to fall
  // back to the automatic emulator/desktop defaults.
  // ApiConfig.overrideBaseUrl = 'http://192.168.8.187:3000/api';

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const EarlyLearningApp());
}
