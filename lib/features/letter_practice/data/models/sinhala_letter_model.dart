import 'letter_stroke_model.dart';

class SinhalaLetterModel {
  const SinhalaLetterModel({
    required this.id,
    required this.char,
    required this.displayName,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.strokes,
  });

  final String id;
  final String char;
  final String displayName;
  final double canvasWidth;
  final double canvasHeight;
  final List<LetterStrokeModel> strokes;

  bool get hasStrokePaths => strokes.any((stroke) => stroke.hasPath);

  factory SinhalaLetterModel.fromJson(Map<String, dynamic> json) {
    final canvasSize = Map<String, dynamic>.from(
      (json['canvasSize'] as Map?) ?? const {},
    );
    final strokesJson = (json['strokes'] as List<dynamic>? ?? const []);

    return SinhalaLetterModel(
      id: json['id'] as String? ?? '',
      char: json['char'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      canvasWidth: (canvasSize['width'] as num?)?.toDouble() ?? 400,
      canvasHeight: (canvasSize['height'] as num?)?.toDouble() ?? 400,
      strokes: strokesJson
          .map(
            (stroke) => LetterStrokeModel.fromJson(
              Map<String, dynamic>.from(stroke as Map),
            ),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'char': char,
      'displayName': displayName,
      'canvasSize': {
        'width': canvasWidth,
        'height': canvasHeight,
      },
      'strokes':
          strokes.map((stroke) => stroke.toJson()).toList(growable: false),
    };
  }
}
