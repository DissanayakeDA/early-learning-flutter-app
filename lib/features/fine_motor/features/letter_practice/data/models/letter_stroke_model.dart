class LetterStrokeModel {
  const LetterStrokeModel({
    required this.id,
    required this.svgPath,
  });

  final String id;
  final String svgPath;

  bool get hasPath => svgPath.trim().isNotEmpty;

  factory LetterStrokeModel.fromJson(Map<String, dynamic> json) {
    return LetterStrokeModel(
      id: json['id'] as String? ?? '',
      svgPath: json['svgPath'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'svgPath': svgPath,
    };
  }
}
