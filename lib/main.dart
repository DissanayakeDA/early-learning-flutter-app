import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/presentation/screens/auth_gate.dart';
import 'core/services/storage_service.dart';
import 'core/content/content_flag_service.dart';
import 'core/config/api_config.dart';
import 'features/theme_map/screens/theme_map_screen.dart';

import 'core/utils/tts_helper.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Dev backend address. A physical phone can't use `localhost` or the emulator
  // alias `10.0.2.2` — it must reach this PC by its LAN IP. Update this if your
  // computer's Wi-Fi address changes (run `ipconfig`), or remove it to fall
  // back to the automatic emulator/desktop defaults.
  ApiConfig.overrideBaseUrl = 'http://192.168.8.187:3000/api';
  
  final storage = StorageService();
  await storage.init();
  await TtsHelper.init();

  // Warm the super-admin content flags from local cache so the first screen
  // already hides any disabled activities; refresh from the backend in the
  // background (non-blocking, ignores errors when offline / signed out).
  await ContentFlagService().loadFromCache();
  unawaited(ContentFlagService().refresh());

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
      ],
      child: const EarlyLearningApp(),
    ),
  );
}

class EarlyLearningApp extends StatelessWidget {
  const EarlyLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Little Explorer World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('si'),
        Locale('ta'),
        Locale('id'),
      ],
      // Set to Sinhala for demonstration
      locale: const Locale('si'),
      home: const AuthGate(),
    );
  }
}

class TestingMenuScreen extends StatelessWidget {
  const TestingMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Development Menu")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMenuBtn(context, "1. Kids: Theme Map World", const ThemeMapScreen()),
        ],
      ),
    );
  }

  Widget _buildMenuBtn(BuildContext context, String title, Widget screen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(20), alignment: Alignment.centerLeft),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
        child: Text(title, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
