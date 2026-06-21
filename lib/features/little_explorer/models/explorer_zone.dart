import '../../../core/localization/localized_text.dart';
import 'explorer_activity.dart';

class ExplorerZone {
  ExplorerZone({
    required this.id,
    required this.title,
    required this.englishTitle,
    required this.icon,
    required this.description,
    required this.color,
    required this.activities,
    this.imageAsset,
    this.siIntroAudioPaths = const [],
  });

  final String id;
  final LocalizedText title;
  final String englishTitle;
  final String icon;
  final LocalizedText description;
  final int color;
  final List<ExplorerActivity> activities;
  final String? imageAsset;
  final List<String> siIntroAudioPaths;

  double get progress {
    if (activities.isEmpty) return 0;
    return activities.where((activity) => activity.isCompleted).length /
        activities.length;
  }
}
