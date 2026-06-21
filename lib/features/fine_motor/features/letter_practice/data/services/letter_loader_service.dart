import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sinhala_letter_model.dart';

class LetterLoaderService {
  const LetterLoaderService();

  // Namespaced copy of this module's letter data so it doesn't collide with the
  // app's existing `letter_practice` feature, which ships its own
  // `assets/letters/sinhala_letters.json` with different content.
  static const String assetPath = 'assets/letters/sinhala_letters_fine_motor.json';

  Future<List<SinhalaLetterModel>> loadLetters() async {
    final jsonString = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(jsonString);

    final List<dynamic> rawLetters;
    if (decoded is List<dynamic>) {
      rawLetters = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded['letters'] is List<dynamic>) {
      rawLetters = decoded['letters'] as List<dynamic>;
    } else if (decoded is Map && decoded['letters'] is List) {
      rawLetters = List<dynamic>.from(decoded['letters'] as List);
    } else {
      throw const FormatException(
        'Expected a top-level JSON array or an object with a "letters" array.',
      );
    }

    return rawLetters.map((item) {
      if (item is! Map) {
        throw const FormatException('Each letter entry must be a JSON object.');
      }

      return SinhalaLetterModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList(growable: false);
  }
}
