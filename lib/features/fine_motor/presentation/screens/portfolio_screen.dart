import 'package:flutter/material.dart';
import '../../core/constants/app_strings_si.dart';
import '../../core/constants/asset_paths.dart';
import '../../core/localization/app_localizer.dart';
import '../../core/theme/app_colors.dart';
import '../../../../core/assets/app_assets.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import '../widgets/app_background.dart';
import '../widgets/blinking_button.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: ProgressRepository.instance,
            builder: (context, _) {
              final items = ProgressRepository.instance.portfolio;
              return Column(
                children: [
                  _Header(total: ProgressRepository.instance.stars),
                  Expanded(
                    child: items.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: items.length,
                            itemBuilder: (context, i) => _EvidenceCard(item: items[i]),
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int total;
  const _Header({required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 16, 6),
      child: Row(
        children: [
          BlinkingButton(
            child: Material(
              color: AppColors.berry,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).maybePop(),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              Str.portfolio.l10n,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.ink),
            ),
          ),
          Image(image: AppAssets.image(Assets.star), height: 30),
          const SizedBox(width: 4),
          Text(
            '$total',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image(image: AppAssets.image(Assets.panda), height: 140),
          const SizedBox(height: 12),
          Text(
            'සෙල්ලම් කරලා තරු එකතු කරමු!'.l10n,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _EvidenceCard extends StatelessWidget {
  final PortfolioItem item;
  const _EvidenceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: item.level.color, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: item.level.color.withOpacity(0.18), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(Icons.emoji_events_rounded, color: item.level.color, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.titleSi.l10n,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  item.skill.labelSi.l10n,
                  style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: item.level.color, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    item.level.labelSi.l10n,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Icon(
                  Icons.star_rounded,
                  size: 22,
                  color: i < item.stars ? AppColors.sun : Colors.black12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
