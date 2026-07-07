import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:early_learning_flutter_app/app/localization/app_localizations_config.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';
import 'package:early_learning_flutter_app/features/story_lab/story_lab_screen.dart';

void main() {
  testWidgets('app renders Sinhala story lab', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding.seen': true,
      'auth.accessToken': 'demo-offline-token-12345',
    });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizationsConfig.supportedLocales,
        locale: Locale('si'),
        home: StoryLabScreen(),
      ),
    );

    // Allow time for initial build and animations
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('කතා මිතුරා'), findsOneWidget);
    expect(find.text('අත් සෝදන්න අමතක වූ බිනු'), findsOneWidget);
    expect(find.text('සවන් දෙමු'), findsOneWidget);
  });
}
