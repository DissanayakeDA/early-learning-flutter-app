import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/presentation/screens/auth_gate.dart';
import 'core/services/storage_service.dart';
import 'core/content/content_flag_service.dart';
import 'core/localization/language_controller.dart';
import 'core/config/api_config.dart';
import 'features/screen_time/presentation/lock_overlay.dart'
    show ScreenTimeBackBlocker;
import 'features/screen_time/presentation/screen_time_gate.dart';
import 'features/theme_map/screens/theme_map_screen.dart';

import 'package:audioplayers/audioplayers.dart';
import 'core/assets/app_assets.dart';
import 'core/audio/media_focus.dart';
import 'core/utils/tts_helper.dart';
import 'core/utils/theme_sounds.dart';
import 'features/numeracy/widgets/math_dub.dart';
import 'features/sel/widgets/sel_dub.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Registered before runApp so it precedes the WidgetsApp observer and can
  // consume the Android back button while the screen-time lock is showing.
  WidgetsBinding.instance.addObserver(ScreenTimeBackBlocker.instance);

  // Allow all AudioPlayer instances to play simultaneously without stealing
  // focus from each other (background music + voice-overs + game sounds).
  AudioPlayer.global.setAudioContext(AudioContext(
    android: AudioContextAndroid(
      isSpeakerphoneOn: false,
      audioMode: AndroidAudioMode.normal,
      audioFocus: AndroidAudioFocus.none,
      usageType: AndroidUsageType.game,
      contentType: AndroidContentType.music,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: {AVAudioSessionOptions.mixWithOthers},
    ),
  ));

  // Dev backend address. A physical phone can't use `localhost` or the emulator
  // alias `10.0.2.2` — it must reach this PC by its LAN IP. Update this if your
  // computer's Wi-Fi address changes (run `ipconfig`), or remove it to fall
  // back to the automatic emulator/desktop defaults.
  //  ApiConfig.overrideBaseUrl = 'http://192.168.8.184:4225/api';
  ApiConfig.overrideBaseUrl = 'https://brightsteps.duckdns.org/api';
    if (kDebugMode) {
      debugPrint('API baseUrl: ${ApiConfig.baseUrl}');
    }


  final storage = StorageService();
  await storage.init();
  await TtsHelper.init();

  // Load the bundle's asset manifest so AppAssets can serve bundled assets
  // (ones added/updated locally after the S3 migration) from the app bundle
  // and everything else from CloudFront. Must run before any AppAssets call.
  await AppAssets.init();

  // Bridge the numeracy and feelings voice-over engines into the media-focus
  // tracker so the background music mutes while their prompts (audio clips or
  // TTS) are speaking. Videos and the other narration players register
  // themselves where they are created; TTS registers inside the TTS helpers.
  MediaFocus.bindFlag(MathDub.isSpeaking, 'mathDub');
  MediaFocus.bindFlag(SelDub.isSpeaking, 'selDub');

  // Load the saved UI language before the first frame so the app starts in the
  // user's chosen language (Sinhala by default) instead of flashing Sinhala
  // then switching.
  final prefs = await SharedPreferences.getInstance();
  LanguageController.primeScope(prefs);

  // Warm the super-admin content flags from local cache so the first screen
  // already hides any disabled activities; refresh from the backend in the
  // background (non-blocking, ignores errors when offline / signed out).
  await ContentFlagService().loadFromCache();
  unawaited(ContentFlagService().refresh());

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const EarlyLearningApp(),
    ),
  );
}

class EarlyLearningApp extends ConsumerWidget {
  const EarlyLearningApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The active locale comes from the language controller (persisted choice),
    // so switching language in Settings rebuilds the whole tree and re-resolves
    // every localized string. Sinhala-first: the controller defaults to `si`.
    final locale = ref.watch(languageControllerProvider);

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
      locale: locale,
      // Wrap every route in the screen-time gate so the daily-limit lock can be
      // painted over the live navigator without tearing down the current
      // activity (the child resumes exactly where they were once unlocked).
      builder: (context, child) {
        return ScreenTimeGate(
          child: ValueListenableBuilder<bool>(
            valueListenable: ThemeSounds.isAudioPlaying,
            builder: (context, isPlaying, childWidget) {
              return Stack(
                children: [
                  childWidget!,
                  if (isPlaying)
                    const Positioned.fill(
                      child: ModalBarrier(
                        dismissible: false,
                        color: Colors.transparent,
                      ),
                    ),
                ],
              );
            },
            child: child!,
          ),
        );
      },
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
