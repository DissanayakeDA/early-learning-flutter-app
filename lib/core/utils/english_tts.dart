import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../audio/media_focus.dart';

/// Child-friendly English text-to-speech for math and feelings activities.
/// Auto-selects the best available female voice with a playful, cartoon-like
/// tone suitable for young children (ages 3-5).
///
/// Resilient to Android TTS engine bind failures: recreates the underlying
/// [FlutterTts] instance when the engine is not available and retries.
class EnglishTts {
  EnglishTts._();

  /// Default speech rate used everywhere this engine speaks.
  static const double _defaultRate = 0.38;

  /// Extra-slow rate for the youngest audiences (Little Explorer activities,
  /// story narration) — those callers pass this explicitly since 3-5 year
  /// olds following along a story/activity need more time per word than the
  /// app-wide default (still used by math/feelings prompts) allows.
  static const double slowRate = 0.30;

  static FlutterTts? _tts;
  static bool _ready = false;
  static Completer<void>? _initCompleter;

  /// Token used to mute the background music while this engine is speaking.
  static const Object _focusToken = 'englishTts';

  /// Returns a working [FlutterTts], creating a fresh instance if needed.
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

  static Future<void> _doInit() async {
    _ready = false;

    // Dispose any prior instance so Android releases the old engine binding.
    if (_tts != null) {
      try {
        await _tts!.stop();
      } catch (_) {}
      _tts = null;
    }

    _tts = FlutterTts();
    final tts = _tts!;

    // The Android TTS service can take up to a few seconds to bind after the
    // FlutterTts instance is created.  Poll until getLanguages succeeds,
    // which proves the engine is connected.
    bool bound = false;
    for (var attempt = 0; attempt < 8; attempt++) {
      try {
        final langs = await tts.getLanguages;
        if (langs != null && (langs as List).isNotEmpty) {
          bound = true;
          break;
        }
      } catch (_) {}
      await Future.delayed(Duration(milliseconds: 400 * (attempt + 1)));
    }

    if (!bound) {
      debugPrint('EnglishTts: TTS engine failed to bind after retries');
    }

    try { await tts.setLanguage('en-US'); } catch (_) {}
    try { await tts.setSpeechRate(_defaultRate); } catch (_) {}
    try { await tts.setPitch(1.45); } catch (_) {}
    try { await tts.setVolume(1.0); } catch (_) {}
    // awaitSpeakCompletion is controlled per-call in _speakInternal.

    await _pickBestVoice(tts);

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

    _ready = true;
    debugPrint('EnglishTts: engine initialised (bound=$bound)');
  }

  static Future<void> _pickBestVoice(FlutterTts tts) async {
    try {
      final voicesRaw = await tts.getVoices;
      if (voicesRaw == null) return;
      final List<dynamic> voices = List.from(voicesRaw as Iterable);

      final englishVoices = voices
          .where((v) {
            final locale =
                (v['locale'] ?? v['language'] ?? '').toString().toLowerCase();
            return locale.startsWith('en');
          })
          .toList();

      if (englishVoices.isEmpty) return;

      Map<String, dynamic>? best;
      int bestScore = -1;

      for (final v in englishVoices) {
        final name = (v['name'] ?? '').toString().toLowerCase();
        final locale =
            (v['locale'] ?? v['language'] ?? '').toString().toLowerCase();
        int score = 0;

        if (name.contains('female') ||
            name.contains('samantha') ||
            name.contains('zira') ||
            name.contains('hazel') ||
            name.contains('susan') ||
            name.contains('karen') ||
            name.contains('moira') ||
            name.contains('fiona') ||
            name.contains('tessa') ||
            name.contains('sfg') ||
            name.contains('iol')) {
          score += 30;
        }

        if (name.contains('male') && !name.contains('female') ||
            name.contains('james') ||
            name.contains('daniel') ||
            name.contains('david') ||
            name.contains('tpd') ||
            name.contains('tpc')) {
          score -= 20;
        }

        if (name.contains('enhanced') ||
            name.contains('premium') ||
            name.contains('hq') ||
            name.contains('network')) {
          score += 15;
        }

        if (name.contains('local')) {
          score += 5;
        }

        if (locale.contains('en-us') || locale.contains('en_us')) {
          score += 10;
        }

        if (score > bestScore) {
          bestScore = score;
          best = Map<String, dynamic>.from(v as Map);
        }
      }

      if (best != null) {
        await tts.setVoice({
          'name': best['name'].toString(),
          'locale':
              (best['locale'] ?? best['language'] ?? 'en-US').toString(),
        });
        debugPrint(
            'EnglishTts: selected voice "${best['name']}" (${best['locale']})');
      }
    } catch (e) {
      debugPrint('EnglishTts: voice selection failed: $e');
    }
  }

  /// Speak [text] and return immediately. Pass [rate] (e.g. [slowRate]) to
  /// override the app-wide default speed for this utterance.
  static Future<void> speak(String text, {double? rate}) async {
    await _speakInternal(text, wait: false, rate: rate);
  }

  /// Speak [text] and wait until playback finishes. Pass [rate] (e.g.
  /// [slowRate]) to override the app-wide default speed for this utterance.
  static Future<void> speakAndWait(String text, {double? rate}) async {
    await _speakInternal(text, wait: true, rate: rate);
  }

  static Completer<void>? _speaking;

  static Future<void> _speakInternal(
    String text, {
    required bool wait,
    double? rate,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final tts = await _engine();
        try { await tts.stop(); } catch (_) {}
        // Explicitly (re)set the rate on every call — this is a shared
        // singleton engine, so a caller that wants the default must not
        // inherit whatever rate the previous (possibly slow-rate) caller left
        // behind.
        try { await tts.setSpeechRate(rate ?? _defaultRate); } catch (_) {}
        _speaking?.complete();
        _speaking = null;

        if (wait) {
          _speaking = Completer<void>();
        }

        // Mute the background music while this utterance plays; the persistent
        // completion/cancel/error handlers (set in _doInit) release it.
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
            'EnglishTts: speak returned $result, reinitialising (attempt $attempt)');
        _ready = false;
        _speaking?.complete();
        _speaking = null;
        await Future.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      } catch (e) {
        debugPrint(
            'EnglishTts: speak error: $e, reinitialising (attempt $attempt)');
        _ready = false;
        _speaking?.complete();
        _speaking = null;
        await Future.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      }
    }
    // Every attempt failed and no completion handler will fire, so release the
    // music hold we took above.
    MediaFocus.release(_focusToken);
    debugPrint('EnglishTts: speech failed after retries for "$text"');
  }

  /// Stop any current speech.
  static Future<void> stop() async {
    MediaFocus.release(_focusToken);
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
