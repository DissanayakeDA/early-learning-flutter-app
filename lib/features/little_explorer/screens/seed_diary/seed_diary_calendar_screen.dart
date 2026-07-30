import 'package:flutter/material.dart';

import '../../../../core/localization/localized_text.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/seed_diary_api_service.dart';
import '../../data/seed_diary_observation_model.dart';
import '../../models/explorer_activity.dart';
import '../../widgets/explorer_background.dart';
import '../../widgets/explorer_title_bar.dart';
import '../../widgets/seed_diary/seed_diary_observation_card.dart';
import '../../widgets/seed_diary/seed_diary_timeline_widget.dart';
import '../../widgets/seed_diary/seed_diary_ui_kit.dart';
import 'seed_diary_observation_screen.dart';

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The diary's "home base" once Day 1 is saved: a month calendar (with a
/// thumbnail on every day that has a saved observation) plus the horizontal
/// progress timeline below it. Also the screen `SeedDiaryIntroScreen` jumps
/// straight to when the child already has history.
class SeedDiaryCalendarScreen extends StatefulWidget {
  const SeedDiaryCalendarScreen({
    required this.activity,
    required this.color,
    this.weatherMode = false,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;
  final bool weatherMode;

  @override
  State<SeedDiaryCalendarScreen> createState() =>
      _SeedDiaryCalendarScreenState();
}

class _SeedDiaryCalendarScreenState extends State<SeedDiaryCalendarScreen> {
  final _api = SeedDiaryApiService();
  List<SeedDiaryObservation> _observations = [];
  bool _loading = true;
  String? _error;
  String? _childId;
  DateTime _displayedMonth =
      DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.weatherMode) {
        SeedDiaryAudio.speak(
          siAudioPath: 'assets/audio/little_explorer/sinhala/see_calendar.wav',
          taText: 'நாட்காட்டியைப் பார்க்கவும்.',
          enText: 'View the calendar.',
        );
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final childId = _childId ?? await AuthService().activeChildId();
      if (childId == null) {
        setState(() {
          _loading = false;
          _error = 'No active child profile selected.';
        });
        return;
      }
      final observations =
          await _api.getObservations(childId, widget.activity.id);
      if (!mounted) return;
      setState(() {
        _childId = childId;
        _observations = observations;
        _loading = false;
      });
    } on SeedDiaryException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.message;
        });
      }
    }
  }

  bool get _hasTodayEntry {
    final today = DateTime.now();
    return _observations.any((o) => _isSameDay(o.observationDate, today));
  }

  Future<void> _addTodayObservation() async {
    await SeedDiaryAudio.speak(
      siAudioPath: 'assets/audio/little_explorer/sinhala/today_note.wav',
      taText: 'இன்றைய பதிவைச் சேர்க்கவும்.',
      enText: "Add today's note.",
    );
    if (!mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        settings: kSeedDiaryRouteSettings,
        builder: (_) => SeedDiaryObservationScreen(
          activity: widget.activity,
          color: widget.color,
        ),
      ),
    );
    if (saved == true) _load();
  }

  void _showDetail(SeedDiaryObservation observation) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: SeedDiaryObservationCard(
          observation: observation,
          color: widget.color,
        ),
      ),
    );
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: widget.activity.title.of(context),
          color: color,
          decoration: '📅',
        ),
      ),
      floatingActionButton: (!widget.weatherMode &&
              !_loading &&
              !_hasTodayEntry)
          ? FloatingActionButton.extended(
              backgroundColor: color,
              onPressed: _addTodayObservation,
              icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
              label: Text(
                _addObservationLabel(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: ExplorerBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? _ErrorState(message: _error!, onRetry: _load, color: color)
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                        children: [
                          _MonthHeader(
                            month: _displayedMonth,
                            color: color,
                            onPrev: () => _changeMonth(-1),
                            onNext: () => _changeMonth(1),
                          ),
                          const SizedBox(height: 12),
                          _MonthGrid(
                            month: _displayedMonth,
                            observations: _observations,
                            color: color,
                            onTapDay: _showDetail,
                          ),
                          const SizedBox(height: 24),
                          if (_observations.isNotEmpty) ...[
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                _timelineTitle(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF33433C),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SeedDiaryTimelineWidget(
                              observations: _observations,
                              color: color,
                              onTapDay: _showDetail,
                            ),
                          ],
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  String _addObservationLabel() {
    switch (AppLanguageScope.code) {
      case 'ta':
        return 'இன்று பதிவு செய்';
      case 'en':
        return 'Add Today';
      default:
        return 'අද සටහන';
    }
  }

  String _timelineTitle() {
    switch (AppLanguageScope.code) {
      case 'ta':
        return widget.weatherMode ? 'வானிலை வரலாறு' : 'வளர்ச்சி பயணம்';
      case 'en':
        return widget.weatherMode ? 'Weather History' : 'Growth Timeline';
      default:
        return widget.weatherMode ? 'කාලගුණ ඉතිහාසය' : 'වර්ධන ගමන';
    }
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.color,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final Color color;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _RoundIconButton(
            icon: Icons.chevron_left_rounded, color: color, onTap: onPrev),
        Text(
          '${_monthNames[month.month - 1]} ${month.year}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        _RoundIconButton(
            icon: Icons.chevron_right_rounded, color: color, onTap: onNext),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton(
      {required this.icon, required this.color, required this.onTap});

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.observations,
    required this.color,
    required this.onTapDay,
  });

  final DateTime month;
  final List<SeedDiaryObservation> observations;
  final Color color;
  final ValueChanged<SeedDiaryObservation> onTapDay;

  static const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1; // Monday-first grid
    final today = DateTime.now();

    final byDay = <int, SeedDiaryObservation>{};
    for (final o in observations) {
      if (o.observationDate.year == month.year &&
          o.observationDate.month == month.month) {
        byDay[o.observationDate.day] = o;
      }
    }

    return SeedDiaryCard(
      color: color,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: _weekdayLabels
                .map((l) => Expanded(
                      child: Center(
                        child: Text(l,
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.grey.shade600,
                                fontSize: 12)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemCount: leadingEmpty + daysInMonth,
            itemBuilder: (context, index) {
              if (index < leadingEmpty) return const SizedBox.shrink();
              final day = index - leadingEmpty + 1;
              final date = DateTime(month.year, month.month, day);
              final observation = byDay[day];
              final isToday = _isSameDay(date, today);

              return GestureDetector(
                onTap: observation == null ? null : () => onTapDay(observation),
                child: Container(
                  decoration: BoxDecoration(
                    color: observation != null
                        ? color.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday ? Border.all(color: color, width: 2) : null,
                  ),
                  alignment: Alignment.center,
                  child: observation != null
                      ? SeedDiaryObservationImage(
                          observation: observation,
                          width: 30,
                          height: 30,
                          borderRadius: 8,
                        )
                      : Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isToday ? FontWeight.w900 : FontWeight.w600,
                            color: isToday ? color : Colors.grey.shade700,
                          ),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState(
      {required this.message, required this.onRetry, required this.color});

  final String message;
  final VoidCallback onRetry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SeedDiaryPrimaryButton(
                color: color, label: 'Retry', onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
