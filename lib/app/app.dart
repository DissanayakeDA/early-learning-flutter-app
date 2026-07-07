import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'localization/app_localizations_config.dart';
import '../features/auth/presentation/screens/auth_gate.dart';
import '../l10n/app_localizations.dart';

class EarlyLearningApp extends StatelessWidget {
  const EarlyLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sinhala First Learning',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('si'),
      supportedLocales: AppLocalizationsConfig.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthGate(),
    );
  }
}
