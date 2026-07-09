import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../audio/media_focus.dart';

/// Tamil text-to-speech, used where no recorded Tamil voice-over exists (for
/// example, a story's title on the cover page). Mirrors [EnglishTts]'s simple
/// speak/stop interface but keeps voice selection minimal since Tamil device
/// voices are far less varied than English ones.
class TamilTts {
  TamilTts._();

  static FlutterTts? _tts;
  static bool _ready = false;
  static Completer<void>? _initCompleter;

  /// Token used to mute the background music while this engine is speaking.
  static const Object _focusToken = 'tamilTts';

  static Future<FlutterTts> _engine() async {
    if (_ready && _tts != null) return _tts!;

    // Prevent parallel init attempts.
    if (_initCompleter != null) {
      await _initCompleter!.future;
      return _tts!;
    }

    _initCompleter = Completer<void>();
    try {
      await _doInit();
    } finally {
      _initCompleter!.complete();
      _initCompleter = null;
    }
    return _tts!;
  }

  /// Set once [_doInit] has run, so callers/diagnostics can tell whether the
  /// device actually has a usable Tamil voice instead of just guessing.
  static bool? lastKnownAvailable;

  static Future<void> _doInit() async {
    _ready = false;

    // Dispose any prior instance so Android releases the old engine binding.
    if (_tts != null) {
      try {
        await _tts!.stop();
      } catch (_) {}
      _tts = null;
    }

    final tts = FlutterTts();

    // The Android TTS service can take up to a few seconds to bind after the
    // FlutterTts instance is created. Poll until getLanguages succeeds,
    // which proves the engine is connected — calling speak() before that
    // finishes gets silently swallowed (no audio, no error).
    bool bound = false;
    List<String> languages = const [];
    for (var attempt = 0; attempt < 8; attempt++) {
      try {
        final langs = await tts.getLanguages;
        if (langs != null && (langs as List).isNotEmpty) {
          bound = true;
          languages = langs.map((e) => e.toString()).toList();
          break;
        }
      } catch (_) {}
      await Future.delayed(Duration(milliseconds: 400 * (attempt + 1)));
    }

    if (!bound) {
      debugPrint('TamilTts: TTS engine failed to bind after retries');
    }

    // Different engines/devices register Tamil under different tags
    // ('ta-IN', 'ta_IN', 'ta-LK', or bare 'ta') — don't hardcode 'ta-IN' and
    // assume it matches; pick whatever Tamil variant the engine actually
    // reports, and fall back to 'ta-IN' only as a last resort.
    final tamilMatches =
        languages.where((l) => l.toLowerCase().startsWith('ta')).toList();
    final resolvedLocale = tamilMatches.firstWhere(
      (l) => l.toLowerCase() == 'ta-in',
      orElse: () => tamilMatches.isNotEmpty ? tamilMatches.first : 'ta-IN',
    );
    if (tamilMatches.isEmpty && bound) {
      debugPrint(
          'TamilTts: no Tamil locale found among this engine\'s languages '
          '($languages) — this device/engine likely has no Tamil voice '
          'installed. On Android: Settings > System > Languages & input > '
          'Text-to-speech output > (engine) gear icon > Install voice data '
          '> Tamil. Speech will likely stay silent until that\'s installed.');
    }

    try {
      final available = await tts.isLanguageAvailable(resolvedLocale);
      lastKnownAvailable = available == true;
      if (available != true) {
        debugPrint(
            'TamilTts: "$resolvedLocale" not reported available (isLanguageAvailable='
            '$available) — speech may stay silent.');
      }
    } catch (_) {}

    try {
      final setResult = await tts.setLanguage(resolvedLocale);
      debugPrint('TamilTts: setLanguage("$resolvedLocale") -> $setResult');
    } catch (e) {
      debugPrint('TamilTts: setLanguage("$resolvedLocale") threw: $e');
    }
    try { await tts.setSpeechRate(0.38); } catch (_) {}
    try { await tts.setPitch(1.05); } catch (_) {}
    try { await tts.setVolume(1.0); } catch (_) {}

    // Persistent handlers: release the background-music hold and settle any
    // pending "speak and wait" completer whenever speech ends, is cancelled,
    // or errors — for both the fire-and-forget and awaited speak paths.
    tts.setCompletionHandler(() {
      MediaFocus.release(_focusToken);
      _speaking?.complete();
      _speaking = null;
    });
    tts.setCancelHandler(() {
      MediaFocus.release(_focusToken);
      _speaking?.complete();
      _speaking = null;
    });
    tts.setErrorHandler((_) {
      MediaFocus.release(_focusToken);
      _speaking?.complete();
      _speaking = null;
    });

    _tts = tts;
    _ready = true;
    debugPrint(
        'TamilTts: engine initialised (bound=$bound, locale=$resolvedLocale)');
  }

  /// Speak [text] and return immediately.
  static Future<void> speak(String text) async {
    await _speakInternal(text, wait: false);
  }

  /// Speak [text] and wait until playback finishes.
  static Future<void> speakAndWait(String text) async {
    await _speakInternal(text, wait: true);
  }

  static Completer<void>? _speaking;

  static Future<void> _speakInternal(String text, {required bool wait}) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final tts = await _engine();
        try { await tts.stop(); } catch (_) {}
        _speaking?.complete();
        _speaking = null;

        if (wait) {
          _speaking = Completer<void>();
        }

        MediaFocus.acquire(_focusToken);
        final result = await tts.speak(text);
        if (result == 1) {
          // If the platform completion callback never fires (rare engine
          // quirk), don't let a caller waiting on this hang forever.
          if (wait) {
            await _speaking?.future.timeout(const Duration(seconds: 20),
                onTimeout: () {});
          }
          return;
        }

        debugPrint(
            'TamilTts: speak returned $result, reinitialising (attempt $attempt)');
        _ready = false;
        _speaking?.complete();
        _speaking = null;
        await Future.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      } catch (e) {
        debugPrint(
            'TamilTts: speak error: $e, reinitialising (attempt $attempt)');
        _ready = false;
        _speaking?.complete();
        _speaking = null;
        await Future.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      }
    }
    // Every attempt failed and no completion handler will fire, so release
    // the music hold we took above.
    MediaFocus.release(_focusToken);
    debugPrint('TamilTts: speech failed after retries for "$text"');
  }

  /// Stop any current speech.
  static Future<void> stop() async {
    MediaFocus.release(_focusToken);
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
