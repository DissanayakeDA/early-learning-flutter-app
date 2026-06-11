import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/presentation/screens/auth_gate.dart';
import 'core/services/storage_service.dart';
import 'core/config/api_config.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Optional dev override. Pass `--dart-define=API_BASE_URL=http://<host>:3000/api`
  // when you need a specific machine/IP; otherwise ApiConfig falls back to the
  // automatic desktop/emulator host selection.
  const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  if (apiBaseUrl.isNotEmpty) {
    ApiConfig.overrideBaseUrl = apiBaseUrl;
  }
  
  final storage = StorageService();
  await storage.init();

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
