import 'package:flutter/material.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/localization/localized_text.dart';
import '../../data/seed_diary_observation_model.dart';
import 'seed_diary_ui_kit.dart';

/// Read-only display of a single saved [SeedDiaryObservation] — the status
/// image/label plus whatever optional evidence was recorded. Used by the
/// calendar day-detail sheet; a compact variant feeds the timeline strip.
class SeedDiaryObservationCard extends StatelessWidget {
  const SeedDiaryObservationCard({
    required this.observation,
    this.color = const Color(0xFF558B2F),
    this.compact = false,
    super.key,
  });

  final SeedDiaryObservation observation;
  final Color color;

  /// Compact mode drops the note/leaf/height/photo details — used for the
  /// small timeline chips.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final lang = AppLanguageScope.code;
    final label = observation.selectedLabelFor(lang);
    final predictionLabel = observation.predictionLabelFor(lang);
    final date = observation.observationDate;
    final dateText = '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    return SeedDiaryCard(
      color: color,
      padding: EdgeInsets.all(compact ? 10 : 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SeedDiaryObservationImage(
            observation: observation,
            width: compact ? 64 : 120,
            height: compact ? 64 : 120,
            borderRadius: compact ? 12 : 18,
          ),
          SizedBox(height: compact ? 6 : 10),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 12 : 17,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF33433C),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 4),
            Text(
              dateText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade600,
              ),
            ),
            if (predictionLabel != null) ...[
              const SizedBox(height: 10),
              _DetailRow(icon: '🔮', text: predictionLabel),
            ],
            if (observation.note != null && observation.note!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _DetailRow(icon: '📝', text: observation.note!),
            ],
            if (observation.leafCount != null) ...[
              const SizedBox(height: 6),
              _DetailRow(icon: '🍃', text: '${observation.leafCount} leaves'),
            ],
            if (observation.heightNote != null &&
                observation.heightNote!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _DetailRow(icon: '📏', text: observation.heightNote!),
            ],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
          ),
        ),
      ],
    );
  }
}

/// Prefers the child's uploaded plant photo and falls back to the selected
/// built-in observation image when no upload exists or loading fails.
class SeedDiaryObservationImage extends StatelessWidget {
  const SeedDiaryObservationImage({
    required this.observation,
    required this.width,
    required this.height,
    this.borderRadius = 14,
    super.key,
  });

  final SeedDiaryObservation observation;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = observation.photoUrl;
    if (url == null || url.isEmpty) return _fallback();
    final resolved = url.startsWith('http') ? url : '$_origin$url';
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        resolved,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      ),
    );
  }

  Widget _fallback() => SeedDiaryImage(
        assetPath: observation.selectedImageAsset,
        width: width,
        height: height,
        borderRadius: borderRadius,
      );

  String get _origin => ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
}

class PhotoPreview extends StatelessWidget {
  const PhotoPreview({required this.url, super.key});

  /// Either an absolute URL already, or a server-relative path like
  /// `/uploads/chat/xyz.jpg` returned by the upload endpoint — resolved
  /// against the API's origin (not its `/api`-prefixed [ApiConfig.baseUrl]).
  final String url;

  @override
  Widget build(BuildContext context) {
    final resolved = url.startsWith('http') ? url : '$_origin$url';
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        resolved,
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }

  String get _origin => ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
}
