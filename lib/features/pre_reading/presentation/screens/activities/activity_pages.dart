import 'dart:math';
import 'package:flutter/material.dart';
import 'package:characters/characters.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/constants/assets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/audio_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/recording/voice_record_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/activity_video_popup.dart';
import '../../../../../core/assets/app_assets.dart';

mixin ActivityEvidenceMixin<T extends StatefulWidget> on State<T> {
  Future<void> saveEvidence({
    required LearningModule module,
    required LearningActivity activity,
    required AgeLevel level,
    required bool correct,
    required int attempts,
    required int replays,
    required String outcome,
    String? note,
  }) async {
    await EvidenceService.instance.add(EvidenceEvent(
      moduleId: module.id,
      activityId: activity.id,
      skillArea: activity.skillArea,
      outcome: outcome,
      correct: correct,
      attempts: attempts,
      replays: replays,
      level: level,
      timestamp: DateTime.now(),
      note: note,
    ));
  }

  Future<void> reward(bool correct) async {
    await AudioService.instance.playAsset(correct ? AudioAssets.success : AudioAssets.tryAgain);
  }
}

class ActivityShell extends StatelessWidget {
  const ActivityShell({super.key, required this.module, required this.activity, required this.child, this.celebrate = false});
  final LearningModule module;
  final LearningActivity activity;
  final Widget child;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      backgroundAsset: module.backgroundAsset,
      darkScrim: .18,
      child: Stack(
        children: [
          Column(
            children: [
              _ActivityTopBar(module: module, activity: activity),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight - 38),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 780),
                            child: ActivityBodyPanel(child: child),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          CelebrationOverlay(show: celebrate),
          ActivityVideoPopup(activityId: activity.id),
        ],
      ),
    );
  }
}

class _ActivityTopBar extends StatelessWidget {
  const _ActivityTopBar({required this.module, required this.activity});
  final LearningModule module;
  final LearningActivity activity;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
      child: Row(
        children: [
          CircleIconButton(icon: Icons.arrow_back_rounded, color: AppColors.berry, onTap: () => Navigator.of(context).maybePop(), size: 52),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [module.color, module.color.withOpacity(.72)]),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Text(L.v(activity.titleSi), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(width: 8),
          CircleIconButton(
            icon: Icons.volume_up_rounded,
            color: AppColors.mint,
            onTap: () async {
              await AudioService.instance.playAsset(AudioAssets.tap);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(L.v(activity.descriptionSi)), duration: const Duration(seconds: 2)),
                );
              }
            },
            size: 52,
          ),
        ],
      ),
    );
  }
}

List<T> seeded<T>(List<T> items, String seed, int take) {
  final copy = List<T>.from(items);
  copy.shuffle(Random(seed.hashCode));
  return copy.take(take).toList();
}

class SoundChoiceActivityPage extends StatefulWidget {
  const SoundChoiceActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<SoundChoiceActivityPage> createState() => _SoundChoiceActivityPageState();
}

class _SoundChoiceActivityPageState extends State<SoundChoiceActivityPage> with ActivityEvidenceMixin {
  late SoundItem target;
  late List<SoundItem> choices;
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('හඬ අසා රූපය තෝරන්න.');

  @override
  void initState() {
    super.initState();
    final pool = _poolFor(widget.activity.id);
    target = seeded(pool, widget.activity.id, 1).first;
    final distractors = seeded(pool.where((e) => e.id != target.id).toList(), '${widget.activity.id}d', widget.level.choiceCount - 1);
    choices = [target, ...distractors]..shuffle(Random(widget.activity.id.hashCode + 77));
  }

  List<SoundItem> _poolFor(String id) {
    if (id.contains('animal')) return AppContent.animalSounds;
    if (id.contains('vehicle')) return AppContent.vehicleSounds;
    if (id.contains('nature')) return AppContent.natureSounds;
    if (id.contains('home')) return AppContent.homeSounds;
    return AppContent.simpleSoundItems;
  }

  Future<void> _play() async {
    setState(() => replays++);
    await AudioService.instance.playAsset(target.audioAsset);
  }

  Future<void> _choose(SoundItem item) async {
    attempts++;
    final ok = item.id == target.id;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හරි, ඔයා හොඳට අහලා තෝරලා තියෙනවා.') : L.v('ආයෙත් අහලා තෝරමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: L.v(item.labelSi));
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        BigRoundButton(label: L.v('හඬ අහන්න'), icon: Icons.volume_up_rounded, onTap: _play, color: widget.module.color),
        const SizedBox(height: 12),
        ReadablePrompt(text: feedback, color: widget.module.color, icon: Icons.hearing_rounded),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: widget.level == AgeLevel.nursery ? 2 : 2,
          childAspectRatio: .92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: choices.map((item) => ImageCard(asset: item.imageAsset, label: L.v(item.labelSi), onTap: () => _choose(item), color: widget.module.color)).toList(),
        ),
      ]),
    );
  }
}

class SoundPictureDragActivityPage extends StatefulWidget {
  const SoundPictureDragActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<SoundPictureDragActivityPage> createState() => _SoundPictureDragActivityPageState();
}

class _SoundPictureDragActivityPageState extends State<SoundPictureDragActivityPage> with ActivityEvidenceMixin {
  late SoundItem target;
  late List<SoundItem> choices;
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('හඬ බබල් එක ගැළපෙන රූපයට ඇද දමන්න.');

  @override
  void initState() {
    super.initState();
    final pool = _poolFor(widget.activity.id);
    target = seeded(pool, widget.activity.id, 1).first;
    final count = widget.activity.id.contains('two') ? 2 : widget.level.choiceCount;
    final distractors = seeded(pool.where((e) => e.id != target.id).toList(), '${widget.activity.id}x', count - 1);
    choices = [target, ...distractors]..shuffle(Random(widget.activity.id.hashCode));
    if (widget.activity.id.contains('two')) {
      feedback = L.v('හඬ අහලා රූප දෙකෙන් හරි එක තෝරමු.');
    } else if (widget.activity.id.contains('hidden')) {
      feedback = L.v('හඬ කරන රූපය හොයලා තට්ටු කරන්න.');
    }
  }

  List<SoundItem> _poolFor(String id) {
    if (id.contains('two')) return AppContent.simpleSoundItems.take(8).toList();
    if (id.contains('four')) return AppContent.simpleSoundItems;
    if (id.contains('hidden')) return [...AppContent.animalSounds.take(3), ...AppContent.vehicleSounds.take(3), ...AppContent.natureSounds.take(2), ...AppContent.homeSounds.take(2)];
    return AppContent.simpleSoundItems;
  }

  Future<void> _play() async {
    setState(() => replays++);
    await AudioService.instance.playAsset(target.audioAsset);
  }

  Future<void> _drop(SoundItem item) async {
    attempts++;
    final ok = item.id == target.id;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හොඳයි. හඬට රූපය ගැළපුණා.') : L.v('කමක් නැහැ. ආයෙත් අහලා බලමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: L.v(item.labelSi));
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Draggable<SoundItem>(
            data: target,
            feedback: Material(color: Colors.transparent, child: _SoundBubble(color: widget.module.color, small: true)),
            childWhenDragging: Opacity(opacity: .35, child: _SoundBubble(color: widget.module.color)),
            child: _SoundBubble(color: widget.module.color),
          ),
          const SizedBox(width: 16),
          BigRoundButton(label: L.v('හඬ අහන්න'), icon: Icons.volume_up_rounded, onTap: _play, color: widget.module.color),
        ]),
        const SizedBox(height: 10),
        ReadablePrompt(text: feedback, color: widget.module.color, icon: Icons.touch_app_rounded, fontSize: 20),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: choices.map((item) => DragTarget<SoundItem>(
                builder: (context, candidates, rejected) => ImageCard(
                  asset: item.imageAsset,
                  label: L.v(item.labelSi),
                  selected: candidates.isNotEmpty,
                  color: widget.module.color,
                  onTap: () => _drop(item),
                ),
                onAcceptWithDetails: (_) => _drop(item),
              )).toList(),
        ),
      ]),
    );
  }
}

class _SoundBubble extends StatelessWidget {
  const _SoundBubble({required this.color, this.small = false});
  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: small ? 90 : 120,
      height: small ? 90 : 120,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Colors.white, color.withOpacity(.75)]), boxShadow: [BoxShadow(color: color.withOpacity(.25), blurRadius: 18)]),
      child: const Icon(Icons.graphic_eq_rounded, size: 54, color: Colors.white),
    );
  }
}

class RhythmActivityPage extends StatefulWidget {
  const RhythmActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<RhythmActivityPage> createState() => _RhythmActivityPageState();
}

class _RhythmActivityPageState extends State<RhythmActivityPage> with ActivityEvidenceMixin {
  late List<String> sequence;
  final tapped = <String>[];
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('1. තාලය අහමු. 2. පහළ බොත්තම් එකින් එක තට්ටු කරමු.');

  @override
  void initState() {
    super.initState();
    sequence = widget.level == AgeLevel.nursery ? ['clap', 'tap'] : ['clap', 'tap', 'clap'];
    if (widget.activity.id.contains('drum')) sequence = widget.level == AgeLevel.nursery ? ['drum', 'tap'] : ['drum', 'tap', 'clap'];
    if (widget.activity.id.contains('slow')) sequence = ['tap', 'tap', 'tap', 'clap'];
    if (widget.activity.id.contains('rhyme')) sequence = widget.level == AgeLevel.nursery ? ['clap', 'clap'] : ['clap', 'clap', 'tap'];
    if (widget.activity.id.contains('animal')) sequence = widget.level == AgeLevel.nursery ? ['drum', 'clap'] : ['drum', 'clap', 'tap'];
  }

  Future<void> _playSequence() async {
    setState(() {
      replays++;
      feedback = L.v('දැන් තරු පේළිය වගේ බොත්තම් තට්ටු කරමු.');
    });
    for (final s in sequence) {
      await AudioService.instance.playAsset(_audioFor(s));
      await Future<void>.delayed(const Duration(milliseconds: 360));
    }
  }

  String _audioFor(String s) => switch (s) {
        'clap' => AudioAssets.clap,
        'drum' => AudioAssets.drum,
        _ => AudioAssets.tap,
      };

  String get _rhythmPrompt {
    if (widget.activity.id.contains('rhyme')) return L.pick('පැන්ඩා කවි තාලය පෙන්වයි. අහලා අත් ගහමු.', 'பாண்டா பாடல் தாளத்தை காட்டும். கேட்டு கைத்தட்டுவோம்.', 'Panda shows the rhyme rhythm. Listen and clap.');
    if (widget.activity.id.contains('animal')) return L.pick('සත්ව මිතුරාගේ කුඩා තාලය අහලා නැවත කරමු.', 'விலங்கு நண்பனின் சிறிய தாளத்தை கேட்டு மீண்டும் செய்வோம்.', "Listen to the animal friend\'s small rhythm and do it again.");
    if (widget.activity.id.contains('slow')) return L.pick('මන්ද තාලය සහ වේග තාලය අහලා බොත්තම් තට්ටු කරමු.', 'மெது தாளம், வேக தாளம் கேட்டு பொத்தான்களைத் தட்டுவோம்.', 'Listen to the slow and fast rhythm and tap the buttons.');
    return L.v('පැන්ඩා කරන කුඩා තාලය අහලා, ඒ වගේම තට්ටු කරමු.');
  }

  Future<void> _tap(String s) async {
    await AudioService.instance.playAsset(_audioFor(s));
    setState(() => tapped.add(s));
    if (tapped.length == sequence.length) {
      attempts++;
      final ok = tapped.join(',') == sequence.join(',');
      setState(() {
        celebrate = ok;
        feedback = ok ? L.v('තාලය හොඳට නැවත කළා.') : L.v('තාලය ආයෙත් අහලා නැවත කරමු.');
      });
      await reward(ok);
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: tapped.join('-'), note: ok ? 'rhythm_repeat_accuracy' : 'sequence_length_completed:${sequence.length}');
      if (!ok) setState(tapped.clear);
    }
  }

  List<String> get _pads => sequence.toSet().toList();

  String _rhythmEmoji(String id) => switch (id) {
        'clap' => '👏',
        'drum' => '🥁',
        _ => '👆',
      };

  String _rhythmLabel(String id) => switch (id) {
        'clap' => L.v('අත්'),
        'drum' => L.v('බෙර'),
        _ => L.v('තට්ටු'),
      };

  Widget _sequenceTrail() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(sequence.length, (i) {
        final done = tapped.length > i;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 92,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: done ? widget.module.color.withOpacity(.24) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: done ? widget.module.color : Colors.white, width: 3),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(done ? '⭐' : '${i + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
            Text(_rhythmEmoji(sequence[i]), style: const TextStyle(fontSize: 28)),
            Text(_rhythmLabel(sequence[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.ink)),
          ]),
        );
      }),
    );
  }

  Widget _padFor(String id) => switch (id) {
        'clap' => _Pad(label: L.v('අත් ගසමු'), emoji: '👏', icon: Icons.front_hand_rounded, color: Colors.orange, onTap: () => _tap('clap')),
        'drum' => _Pad(label: L.v('බෙර තට්ටු'), emoji: '🥁', icon: Icons.album_rounded, color: Colors.purple, onTap: () => _tap('drum')),
        _ => _Pad(label: L.v('තට්ටු කරමු'), emoji: '👆', icon: Icons.touch_app_rounded, color: Colors.blue, onTap: () => _tap('tap')),
      };

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        FrostedCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Image(image: AppAssets.image(ImgAssets.animalsPanda), height: 86, fit: BoxFit.contain),
            const SizedBox(width: 12),
            Expanded(child: Text(_rhythmPrompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink))),
          ]),
        ),
        const SizedBox(height: 12),
        BigRoundButton(label: L.v('1 තාලය අහමු'), icon: Icons.play_circle_rounded, onTap: _playSequence, color: widget.module.color),
        const SizedBox(height: 12),
        ReadablePrompt(text: feedback, color: widget.module.color, icon: Icons.star_rounded, fontSize: 20),
        const SizedBox(height: 12),
        _sequenceTrail(),
        const SizedBox(height: 16),
        Row(
          children: [
            for (int i = 0; i < _pads.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: _padFor(_pads[i])),
            ]
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => setState(tapped.clear), icon: const Icon(Icons.refresh_rounded), label: Text(L.v('නැවත උත්සාහ කරමු'))),
      ]),
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({required this.label, required this.emoji, required this.icon, required this.color, required this.onTap});
  final String label;
  final String emoji;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        height: 150,
        decoration: BoxDecoration(color: color.withOpacity(.85), borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: color.withOpacity(.25), blurRadius: 14)]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 42)),
            Icon(icon, color: Colors.white, size: 34),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class SameDifferentActivityPage extends StatefulWidget {
  const SameDifferentActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<SameDifferentActivityPage> createState() => _SameDifferentActivityPageState();
}

class _SameDifferentActivityPageState extends State<SameDifferentActivityPage> with ActivityEvidenceMixin {
  late SoundItem first;
  late SoundItem second;
  late String correctAnswer;
  late List<List<SoundItem>> memoryPairs;
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('හඬ දෙක අහලා තෝරමු.');

  @override
  void initState() {
    super.initState();
    final id = widget.activity.id;
    memoryPairs = const [];
    if (id.contains('loud')) {
      first = AppContent.soundItems.firstWhere((e) => e.id == 'thunder');
      second = AppContent.soundItems.firstWhere((e) => e.id == 'water');
      correctAnswer = 'ලොකු';
    } else if (id.contains('same') || id.contains('replay')) {
      first = AppContent.soundItems.firstWhere((e) => e.id == 'dog');
      second = first;
      correctAnswer = 'එක වගේ';
    } else if (id.contains('memory')) {
      final dog = AppContent.soundItems.firstWhere((e) => e.id == 'dog');
      final cat = AppContent.soundItems.firstWhere((e) => e.id == 'cat');
      final cow = AppContent.soundItems.firstWhere((e) => e.id == 'cow');
      final bell = AppContent.soundItems.firstWhere((e) => e.id == 'bell');
      first = bell;
      second = bell;
      correctAnswer = 'එක වගේ';
      memoryPairs = [[dog, dog], [cat, cow], [bell, bell]]..shuffle(Random(id.hashCode));
    } else {
      first = AppContent.soundItems.firstWhere((e) => e.id == 'lion');
      second = AppContent.soundItems.firstWhere((e) => e.id == 'duck');
      correctAnswer = 'වෙනස්';
    }
  }

  Future<void> _playOne(SoundItem item) async {
    setState(() => replays++);
    await AudioService.instance.playAsset(item.audioAsset);
  }

  Future<void> _playBoth() async {
    setState(() => replays++);
    await AudioService.instance.playAsset(first.audioAsset);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    await AudioService.instance.playAsset(second.audioAsset);
  }

  Future<void> _answer(String value) async {
    attempts++;
    final ok = value == correctAnswer;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හොඳයි. ඔයා හොඳට අහලා තෝරලා තියෙනවා.') : L.v('කමක් නැහැ. නැවත අහමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.activity.id.contains('memory')) return _memoryMode();
    final loudMode = widget.activity.id.contains('loud');
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        BigRoundButton(label: L.v('හඬ දෙක අහමු'), icon: Icons.compare_rounded, onTap: _playBoth, color: widget.module.color),
        const SizedBox(height: 12),
        Text(feedback, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 21, color: AppColors.ink)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _SoundPairCard(item: first, label: L.v('1'), color: widget.module.color, onPlay: () => _playOne(first))),
          const SizedBox(width: 12),
          Expanded(child: _SoundPairCard(item: second, label: L.v('2'), color: widget.module.color, onPlay: () => _playOne(second))),
        ]),
        const SizedBox(height: 22),
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
          BigRoundButton(label: loudMode ? L.v('ලොකු හඬ') : L.v('එක වගේ'), icon: Icons.check_circle_rounded, onTap: () => _answer(loudMode ? 'ලොකු' : 'එක වගේ'), color: Colors.green),
          BigRoundButton(label: loudMode ? L.v('මෘදු හඬ') : L.v('වෙනස්'), icon: Icons.change_circle_rounded, onTap: () => _answer(loudMode ? 'මෘදු' : 'වෙනස්'), color: Colors.deepOrange),
        ]),
      ]),
    );
  }

  Widget _memoryMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('එක වගේ හඬ ඇති යුගලය තෝරමු.'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: AppColors.ink)),
        const SizedBox(height: 10),
        FrostedCard(padding: const EdgeInsets.all(12), child: Text(L.v('කාඩ් එකේ සීනු දෙකම අහලා බලන්න. එකම හඬ දෙක තියෙන කාඩ් එක තෝරන්න.'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink))),
        const SizedBox(height: 14),
        Column(children: memoryPairs.map((pair) {
          final okPair = pair[0].id == pair[1].id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SoundPairMemoryCard(
              first: pair[0],
              second: pair[1],
              color: widget.module.color,
              onPlay: () async {
                await AudioService.instance.playAsset(pair[0].audioAsset);
                await Future<void>.delayed(const Duration(milliseconds: 450));
                await AudioService.instance.playAsset(pair[1].audioAsset);
              },
              onChoose: () => _answer(okPair ? 'එක වගේ' : 'වෙනස්'),
            ),
          );
        }).toList()),
      ]),
    );
  }
}


class _SoundPairMemoryCard extends StatelessWidget {
  const _SoundPairMemoryCard({required this.first, required this.second, required this.color, required this.onPlay, required this.onChoose});
  final SoundItem first;
  final SoundItem second;
  final Color color;
  final VoidCallback onPlay;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return FrostedCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Expanded(child: Image(image: AppAssets.image(first.imageAsset), height: 92, fit: BoxFit.contain)),
        const Icon(Icons.add_rounded, color: AppColors.ink),
        Expanded(child: Image(image: AppAssets.image(second.imageAsset), height: 92, fit: BoxFit.contain)),
        const SizedBox(width: 8),
        CircleIconButton(icon: Icons.volume_up_rounded, color: color, onTap: onPlay, size: 48),
        const SizedBox(width: 8),
        CircleIconButton(icon: Icons.touch_app_rounded, color: Colors.green, onTap: onChoose, size: 48),
      ]),
    );
  }
}

class _SoundPairCard extends StatelessWidget {
  const _SoundPairCard({required this.item, required this.label, required this.color, required this.onPlay});
  final SoundItem item;
  final String label;
  final Color color;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return FrostedCard(
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        SizedBox(height: 130, child: Image(image: AppAssets.image(item.imageAsset), fit: BoxFit.contain)),
        const SizedBox(height: 8),
        CircleIconButton(icon: Icons.volume_up_rounded, color: color, onTap: onPlay),
      ]),
    );
  }
}

class StoryBuilderActivityPage extends StatefulWidget {
  const StoryBuilderActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<StoryBuilderActivityPage> createState() => _StoryBuilderActivityPageState();
}

class _StoryBuilderActivityPageState extends State<StoryBuilderActivityPage> with ActivityEvidenceMixin {
  late StorySet story;
  late List<StoryCard> cards;
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('පින්තූර බලමු.');

  @override
  void initState() {
    super.initState();
    if (widget.activity.id.contains('story_01')) {
      story = AppContent.stories.firstWhere((e) => e.id == 'story_01');
    } else if (widget.activity.id.contains('story_02')) {
      story = AppContent.stories.firstWhere((e) => e.id == 'story_02');
    } else if (widget.activity.id.contains('story_03')) {
      story = AppContent.stories.firstWhere((e) => e.id == 'story_03');
    } else {
      story = seeded(AppContent.stories, widget.activity.id, 1).first;
    }
    cards = story.cards.toList()..shuffle(Random(widget.activity.id.hashCode));
  }

  Future<void> _recordResult(bool ok, String outcome) async {
    attempts++;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හොඳයි. කතාව ලස්සනයි.') : L.v('ආයෙත් පින්තූර බලමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: outcome);
  }

  Future<void> _checkOrder() async {
    final sorted = List<StoryCard>.from(cards)..sort((a, b) => a.order.compareTo(b.order));
    final ok = cards.map((e) => e.order).join(',') == sorted.map((e) => e.order).join(',');
    await _recordResult(ok, L.v(story.titleSi));
  }

  Future<void> _playNarration() async {
    setState(() => replays++);
    await AudioService.instance.playAsset(AudioAssets.pageTurn);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.v(story.narrationSi)), duration: const Duration(seconds: 4))); 
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.activity.id;
    if (id.contains('beginning')) return _beginningMode();
    if (id.contains('next')) return _nextMode();
    if (id.contains('memory')) return _memoryMode();
    return _orderMode(showRecord: id.contains('tell'));
  }

  Widget _storyHeader() => Column(children: [
        ReadablePrompt(text: L.v(story.titleSi), color: widget.module.color, icon: Icons.auto_stories_rounded, fontSize: 22),
        const SizedBox(height: 6),
        Text(feedback, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 12),
      ]);

  Widget _beginningMode() {
    final choices = List<StoryCard>.from(story.cards)..shuffle(Random(widget.activity.id.hashCode));
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        _storyHeader(),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 1,
          childAspectRatio: 1.12,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          children: choices.map((card) => ImageCard(asset: card.imageAsset, label: L.v(card.captionSi), onTap: () => _recordResult(card.order == 1, 'beginning_${card.order}'), color: widget.module.color)).toList(),
        ),
      ]),
    );
  }

  Widget _nextMode() {
    final visible = story.cards.first;
    final correct = story.cards[1];
    final wrong = story.cards.length > 2 ? story.cards[2] : story.cards.last;
    final choices = [correct, wrong]..shuffle(Random(widget.activity.id.hashCode));
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        _storyHeader(),
        SizedBox(height: 320, child: ImageCard(asset: visible.imageAsset, label: L.v('මුලින්'), color: widget.module.color)),
        const SizedBox(height: 16),
        Column(children: choices.map((card) => Padding(padding: const EdgeInsets.only(bottom: 12), child: SizedBox(height: 285, child: ImageCard(asset: card.imageAsset, label: L.v(card.captionSi), onTap: () => _recordResult(card.order == correct.order, 'next_${card.order}'), color: widget.module.color)))).toList()),
      ]),
    );
  }

  Widget _memoryMode() {
    final first = story.cards.first;
    final last = story.cards.last;
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        _storyHeader(),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 1,
          childAspectRatio: 1.12,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          children: [
            ImageCard(asset: first.imageAsset, label: L.v('මුලින්'), onTap: () => _recordResult(true, 'first_${story.id}'), color: widget.module.color),
            ImageCard(asset: last.imageAsset, label: L.v('අවසානයේ'), onTap: () => _recordResult(true, 'last_${story.id}'), color: widget.module.color),
            ...story.cards.skip(1).take(2).map((c) => ImageCard(asset: c.imageAsset, label: L.v(c.captionSi), onTap: () => _recordResult(false, 'memory_${c.order}'), color: widget.module.color)),
          ],
        ),
      ]),
    );
  }

  Widget _orderMode({required bool showRecord}) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        _storyHeader(),
        FrostedCard(
          padding: const EdgeInsets.all(12),
          child: Text(L.v('පින්තූර තුන වමෙන් දකුණට කතාවක් වගේ පිළිවෙලට ඇද දමන්න.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 380,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = cards.removeAt(oldIndex);
                cards.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final card = cards[index];
              return Container(
                key: ValueKey('${card.imageAsset}_${card.order}'),
                width: 310,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                child: FrostedCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(children: [
                    CircleAvatar(radius: 24, backgroundColor: widget.module.color, child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                    const SizedBox(height: 8),
                    Expanded(child: Image(image: AppAssets.image(card.imageAsset), width: double.infinity, fit: BoxFit.contain)),
                    const SizedBox(height: 4),
                    const Icon(Icons.drag_indicator_rounded, size: 30, color: AppColors.ink),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
          BigRoundButton(label: L.v('කතාව අහමු'), icon: Icons.record_voice_over_rounded, onTap: _playNarration, color: widget.module.color),
          BigRoundButton(label: L.v('පිළිවෙල බලමු'), icon: Icons.check_rounded, onTap: _checkOrder, color: Colors.green),
          if (showRecord) VoiceRecordButton(activityId: widget.activity.id, module: widget.module, activity: widget.activity, level: widget.level),
        ]),
      ]),
    );
  }
}

class VoiceRecordButton extends StatefulWidget {
  const VoiceRecordButton({super.key, required this.activityId, required this.module, required this.activity, required this.level});
  final String activityId;
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<VoiceRecordButton> createState() => _VoiceRecordButtonState();
}

class _VoiceRecordButtonState extends State<VoiceRecordButton> with ActivityEvidenceMixin {
  bool recording = false;
  String label = 'හඬ සුරකින්න';

  Future<void> _toggle() async {
    if (recording) {
      final path = await VoiceRecordService.instance.stop();
      setState(() {
        recording = false;
        label = path == null ? 'හඬ සුරැකුණේ නැහැ' : 'හඬ සුරැකිණි';
      });
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: path != null, attempts: 1, replays: 0, outcome: 'voice_recording_completed', note: path);
      await reward(path != null);
    } else {
      final path = await VoiceRecordService.instance.start(widget.activityId);
      setState(() {
        recording = path != null;
        label = path == null ? 'මයික් අවසර නැහැ' : 'නවත්වන්න';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BigRoundButton(label: L.v(label), icon: recording ? Icons.stop_circle_rounded : Icons.mic_rounded, onTap: _toggle, color: recording ? Colors.red : Colors.teal);
  }
}

class BookExploreActivityPage extends StatefulWidget {
  const BookExploreActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<BookExploreActivityPage> createState() => _BookExploreActivityPageState();
}

class _BookExploreActivityPageState extends State<BookExploreActivityPage> with ActivityEvidenceMixin {
  final pages = const [
    ImgAssets.screensBookExploration,
    ImgAssets.storiesStory0101,
    ImgAssets.storiesStory0102,
    ImgAssets.storiesStory0103,
    ImgAssets.storiesStory0201,
    ImgAssets.storiesStory0202,
    ImgAssets.storiesStory0203,
    ImgAssets.storiesStory0301,
    ImgAssets.storiesStory0302,
    ImgAssets.storiesStory0303,
  ];
  final covers = const [
    ImgAssets.screensBookExploration,
    ImgAssets.screensPictureStoryBuilder,
    ImgAssets.screensListenToSounds,
    ImgAssets.screensRhythmAwareness,
  ];
  int page = 0;
  int selectedBook = 0;
  int attempts = 0;
  bool celebrate = false;
  String feedback = L.v('පොත බලමු.');
  final Set<String> foundBookParts = {};

  List<String> get activeBookPages {
    if (selectedBook == 1) return const [ImgAssets.storiesStory0101, ImgAssets.storiesStory0102, ImgAssets.storiesStory0103];
    if (selectedBook == 2) return const [ImgAssets.storiesStory0201, ImgAssets.storiesStory0202, ImgAssets.storiesStory0203];
    if (selectedBook == 3) return const [ImgAssets.storiesStory0301, ImgAssets.storiesStory0302, ImgAssets.storiesStory0303];
    return pages;
  }

  String get selectedBookTitle => _bookTitleForIndex(selectedBook);

  String _bookTitleForIndex(int index) => switch (index) {
        1 => L.v('උදෑසන කතාව'),
        2 => L.v('වැස්ස කතාව'),
        3 => L.v('මලක් වවමු'),
        _ => L.v('පොත බලමු'),
      };

  Future<void> _record(bool ok, String outcome) async {
    attempts++;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හොඳයි.') : L.v('ආයෙත් බලමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: 0, outcome: outcome);
  }

  Future<void> _next() async {
    setState(() => page = min(page + 1, activeBookPages.length - 1));
    await AudioService.instance.playAsset(AudioAssets.pageTurn);
    await _record(true, 'page_turn_completed');
  }

  Future<void> _previous() async {
    setState(() => page = max(0, page - 1));
    await AudioService.instance.playAsset(AudioAssets.pageTurn);
  }

  Future<void> _selectBook(int index) async {
    setState(() {
      selectedBook = index;
      page = 0;
      feedback = L.pick('${selectedBookTitle} තෝරාගත්තා. දැන් පිටු බලමු.', '${selectedBookTitle} தேர்ந்தெடுக்கப்பட்டது. பக்கங்களைப் பார்ப்போம்.', "$selectedBookTitle was selected. Now let\'s look at the pages.");
    });
    await AudioService.instance.playAsset(AudioAssets.pageTurn);
    await _record(true, 'book_selected_$index');
  }

  Future<void> _findBookPart(String key) async {
    setState(() {
      foundBookParts.add(key);
      feedback = L.v('හොඳයි. පොතේ කොටසක් හඳුනාගත්තා.');
      celebrate = foundBookParts.length >= 3;
    });
    await reward(true);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: true, attempts: ++attempts, replays: 0, outcome: 'book_part_$key', note: 'found_parts:${foundBookParts.join(',')}');
  }

  Future<void> _readAloud() async {
    await AudioService.instance.playAsset(AudioAssets.pageTurn);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('පොතේ කවරය බලමු. පිටුව හරවමු. පින්තූර බලලා කතාව අහමු.', 'புத்தகத்தின் அட்டையைப் பார்ப்போம். பக்கத்தைத் திருப்புவோம். படங்களைப் பார்த்து கதையை கேட்போம்.', "Let\'s look at the book cover. Turn the page. Look at the pictures and listen to the story.")), duration: const Duration(seconds: 4))); 
    }
    await _record(true, 'read_aloud_used');
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.activity.id;
    if (id.contains('cover')) return _coverMode();
    if (id.contains('choose')) return _chooseBookMode();
    if (id.contains('area')) return _areaMode();
    return _pageMode(readOnly: id.contains('read'));
  }

  Widget _coverMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        ReadablePrompt(text: L.v('පොතේ ඉදිරි කවරය තෝරමු'), color: widget.module.color, icon: Icons.menu_book_rounded, fontSize: 22),
        const SizedBox(height: 12),
        SizedBox(height: 300, child: ImageCard(asset: covers.first, label: L.v('ඉදිරි කවරය'), onTap: () => _record(true, 'front_cover_big_card'), color: widget.module.color)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(covers.length, (index) => ImageCard(asset: covers[index], label: index == 0 ? L.v('ඉදිරි කවරය') : L.v('පොත'), onTap: () => _record(covers[index] == covers.first, 'cover_identified'), color: widget.module.color)),
        ),
      ]),
    );
  }

  Widget _chooseBookMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        ReadablePrompt(text: L.pick('පොතක් තෝරලා, එහි පිටු බලමු', 'ஒரு புத்தகத்தைத் தேர்ந்தெடுத்து பக்கங்களைப் பார்ப்போம்', 'Choose a book and look at its pages'), color: widget.module.color, icon: Icons.local_library_rounded, fontSize: 21),
        const SizedBox(height: 12),
        SizedBox(height: 295, child: ImageCard(asset: covers[selectedBook], label: selectedBookTitle, color: widget.module.color)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(covers.length, (index) => ImageCard(asset: covers[index], label: _bookTitleForIndex(index), selected: selectedBook == index, onTap: () => _selectBook(index), color: widget.module.color)),
        ),
      ]),
    );
  }

  Widget _areaMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        ReadablePrompt(text: L.v('රූපය, වචන, පිටු අංකය තට්ටු කර හොයමු'), color: widget.module.color, icon: Icons.touch_app_rounded, fontSize: 20),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          _BookPartChip(label: L.v('රූපය'), done: foundBookParts.contains('picture')),
          _BookPartChip(label: L.v('වචන'), done: foundBookParts.contains('words')),
          _BookPartChip(label: L.v('පිටු අංකය'), done: foundBookParts.contains('page_number')),
        ]),
        const SizedBox(height: 12),
        FrostedCard(
          child: Stack(children: [
            Image(image: AppAssets.image(pages[1]), height: 430, width: double.infinity, fit: BoxFit.contain),
            Positioned(left: 16, top: 20, child: _TapZone(label: L.v('පින්තූරය'), color: Colors.green, onTap: () => _findBookPart('picture'))),
            Positioned(right: 16, bottom: 28, child: _TapZone(label: L.v('වචන'), color: Colors.deepPurple, onTap: () => _findBookPart('words'))),
            Positioned(left: 16, bottom: 28, child: _TapZone(label: L.v('පිටු අංකය'), color: Colors.orange, onTap: () => _findBookPart('page_number'))),
          ]),
        ),
      ]),
    );
  }

  Widget _pageMode({required bool readOnly}) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        ReadablePrompt(text: L.pick('$selectedBookTitle - පිටුව ${page + 1}', '$selectedBookTitle - பக்கம் ${page + 1}', '$selectedBookTitle - Page ${page + 1}'), color: widget.module.color, icon: Icons.swipe_rounded, fontSize: 20),
        const SizedBox(height: 8),
        Dots(count: activeBookPages.length, active: page + 1, color: widget.module.color),
        const SizedBox(height: 12),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < 0) {
              _next();
            } else if (v > 0) {
              _previous();
            }
          },
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: SizedBox(height: 430, child: ImageCard(key: ValueKey('book_${selectedBook}_$page'), asset: activeBookPages[page], label: page == 0 ? L.v('කවරය') : L.v('පිටුව'), color: widget.module.color))),
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
          BigRoundButton(label: L.v('පෙර'), icon: Icons.arrow_back_rounded, onTap: _previous, color: Colors.blueGrey),
          BigRoundButton(label: L.v('පිටුව'), icon: Icons.arrow_forward_rounded, onTap: _next, color: widget.module.color),
          if (readOnly) BigRoundButton(label: L.v('කතාව අහමු'), icon: Icons.volume_up_rounded, onTap: _readAloud, color: Colors.green),
        ]),
      ]),
    );
  }
}

class _TapZone extends StatelessWidget {
  const _TapZone({required this.label, required this.color, required this.onTap});
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(.85),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
      ),
    );
  }
}

class _BookPartChip extends StatelessWidget {
  const _BookPartChip({required this.label, required this.done});
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: done ? Colors.green.withOpacity(.18) : Colors.white.withOpacity(.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: done ? Colors.green : AppColors.ink.withOpacity(.12), width: 2),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: done ? Colors.green : AppColors.ink, size: 20),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900)),
      ]),
    );
  }
}

class VisualDiscriminationActivityPage extends StatefulWidget {
  const VisualDiscriminationActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<VisualDiscriminationActivityPage> createState() => _VisualDiscriminationActivityPageState();
}

class _VisualDiscriminationActivityPageState extends State<VisualDiscriminationActivityPage> with ActivityEvidenceMixin {
  late List<PictureItem> choices;
  late PictureItem target;
  late String instruction;
  late List<_MemoryCardData> memoryCards;
  final Set<String> matched = {};
  final List<int> openMemory = [];
  int attempts = 0;
  bool celebrate = false;

  bool get isMemoryMode => widget.activity.id.contains('memory');

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    final id = widget.activity.id;
    final fruits = AppContent.pictureItems.where((p) => p.category == 'fruits').toList();
    final animals = AppContent.pictureItems.where((p) => p.category == 'animals').toList();
    final homeObjects = AppContent.pictureItems.where((p) => p.category == 'home').toList();
    final classroomObjects = AppContent.pictureItems.where((p) => p.category == 'book').toList();

    if (id.contains('memory')) {
      final base = seeded([...fruits, ...animals], id, 3);
      memoryCards = [
        for (final item in base) ...[
          _MemoryCardData(item),
          _MemoryCardData(item),
        ],
      ]..shuffle(Random(id.hashCode));
      choices = base;
      target = base.first;
      instruction = L.v('කාඩ් දෙකක් විවෘත කර එකම රූපය ගළපමු.');
      return;
    }

    memoryCards = const [];
    if (id.contains('animal')) {
      target = seeded(animals, id, 1).first;
      choices = [target, ...seeded(animals.where((p) => p.id != target.id).toList(), '${id}d', 3)]..shuffle(Random(id.hashCode));
      instruction = L.pick('${L.v(target.labelSi)} වගේ රූපය හොයමු.', '${L.v(target.labelSi)} போன்ற படத்தைத் தேடு.', 'Find the picture like ${L.v(target.labelSi)}.');
    } else if (id.contains('diff')) {
      final same = seeded(fruits, id, 3);
      final different = seeded(animals, '${id}x', 1).first;
      choices = [...same, different]..shuffle(Random(id.hashCode));
      target = different;
      instruction = L.v('වෙනස් රූපය හොයමු.');
    } else if (id.contains('sort')) {
      if (id.contains('home')) {
        choices = [...seeded(homeObjects, '${id}h', 2), ...seeded(classroomObjects + animals, '${id}c', 2)]..shuffle(Random(id.hashCode));
        target = choices.firstWhere((p) => p.category == 'home');
        instruction = L.v('ගෙදර වස්තු තෝරමු.');
      } else {
        choices = [...seeded(fruits, '${id}f', 2), ...seeded(animals, '${id}a', 2)]..shuffle(Random(id.hashCode));
        target = choices.firstWhere((p) => p.category == 'fruits');
        instruction = L.v('පලතුරු රූප තෝරමු.');
      }
    } else if (id.contains('scan')) {
      if (id.contains('symbol')) {
        target = AppContent.pictureItems.firstWhere((p) => p.id == 'bell_symbol');
        choices = [target, ...seeded(fruits + animals, id, 3)]..shuffle(Random(id.hashCode));
        instruction = L.v('සීනු ලකුණ හොයමු.');
      } else {
        target = AppContent.pictureItems.firstWhere((p) => p.id == 'round_shape');
        choices = [target, ...seeded(fruits + animals, id, 3)]..shuffle(Random(id.hashCode));
        instruction = L.v('රවුම් හැඩය හොයමු.');
      }
    } else {
      target = seeded(fruits, id, 1).first;
      choices = [target, ...seeded(fruits.where((p) => p.id != target.id).toList(), '${id}d', 3)]..shuffle(Random(id.hashCode));
      instruction = L.pick('${L.v(target.labelSi)} වගේ රූපය හොයමු.', '${L.v(target.labelSi)} போன்ற படத்தைத் தேடு.', 'Find the picture like ${L.v(target.labelSi)}.');
    }
  }

  Future<void> _choose(PictureItem item) async {
    attempts++;
    final id = widget.activity.id;
    final ok = id.contains('sort') ? item.category == target.category : item.id == target.id;
    setState(() {
      celebrate = ok;
      if (ok) matched.add(item.id);
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: 0, outcome: L.v(item.labelSi), note: ok ? 'visual_skill_completed' : 'visual_confusion_type:${item.category}');
  }

  Future<void> _chooseMemory(int index) async {
    if (openMemory.contains(index) || matched.contains(memoryCards[index].item.id)) return;
    setState(() => openMemory.add(index));
    if (openMemory.length < 2) return;

    attempts++;
    final firstIndex = openMemory[0];
    final secondIndex = openMemory[1];
    final ok = memoryCards[firstIndex].item.id == memoryCards[secondIndex].item.id;

    if (ok) {
      setState(() {
        matched.add(memoryCards[index].item.id);
        openMemory.clear();
        celebrate = true;
      });
      await reward(true);
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: true, attempts: attempts, replays: 0, outcome: 'memory_pair_${memoryCards[index].item.id}');
    } else {
      setState(() => celebrate = false);
      await reward(false);
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: false, attempts: attempts, replays: 0, outcome: 'memory_pair_retry');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(openMemory.clear);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isMemoryMode) return _memoryMode();
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(instruction, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        if (!widget.activity.id.contains('diff') && !widget.activity.id.contains('sort')) ...[
          const SizedBox(height: 10),
          SizedBox(height: 140, child: ImageCard(asset: target.imageAsset, label: L.v(target.labelSi), color: widget.module.color, showLabel: !widget.activity.id.contains('scan'))),
        ],
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .95,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: choices.map((item) {
            final done = matched.contains(item.id);
            return ImageCard(asset: item.imageAsset, label: L.v(item.labelSi), onTap: () => _choose(item), selected: done, color: widget.module.color);
          }).toList(),
        ),
      ]),
    );
  }

  Widget _memoryMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(instruction, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .95,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(memoryCards.length, (index) {
            final card = memoryCards[index];
            final visible = openMemory.contains(index) || matched.contains(card.item.id);
            return ImageCard(
              asset: visible ? card.item.imageAsset : ImgAssets.animalsPanda,
              label: visible ? L.v(card.item.labelSi) : L.v('මතක කාඩ්'),
              onTap: () => _chooseMemory(index),
              selected: matched.contains(card.item.id),
              color: widget.module.color,
              showLabel: visible,
            );
          }),
        ),
      ]),
    );
  }
}

class _MemoryCardData {
  const _MemoryCardData(this.item);
  final PictureItem item;
}

class LetterSearchActivityPage extends StatefulWidget {
  const LetterSearchActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<LetterSearchActivityPage> createState() => _LetterSearchActivityPageState();
}

class _LetterSearchActivityPageState extends State<LetterSearchActivityPage> with ActivityEvidenceMixin {
  late LetterItem target;
  late List<LetterItem> choices;
  late List<LetterItem> memoryLetters;
  final List<int> openLetterMemory = [];
  final Set<String> matchedLetters = {};
  int attempts = 0;
  bool celebrate = false;
  String feedback = L.v('අකුර හොයමු.');

  @override
  void initState() {
    super.initState();
    target = seeded(AppContent.letters, widget.activity.id, 1).first;
    choices = [target, ...seeded(AppContent.letters.where((l) => l.letter != target.letter).toList(), '${widget.activity.id}l', 3)]..shuffle(Random(widget.activity.id.hashCode));
    memoryLetters = [
      for (final l in seeded(AppContent.letters, '${widget.activity.id}m', 3)) ...[l, l]
    ]..shuffle(Random(widget.activity.id.hashCode + 31));
  }

  Future<void> _choose(LetterItem item) async {
    attempts++;
    final ok = item.letter == target.letter;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හරි අකුර.') : L.v('ආයෙත් බලමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: 0, outcome: item.letter, note: ok ? 'letter_recognition_accuracy' : 'similar_letter_confusion:${item.letter}');
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.activity.id;
    if (id.contains('memory')) return _letterMemoryMode();
    if (id.contains('picture_drag')) return _letterPictureDragMode();
    if (id.contains('picture')) return _pictureMatchMode();
    if (id.contains('shadow')) return _shadowMode();
    if (id.contains('odd')) return _oddMode();
    return _findMode(soundMode: id.contains('sound'));
  }

  Widget _targetBanner() => FrostedCard(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: widget.module.color.withOpacity(.20), borderRadius: BorderRadius.circular(24)),
            child: Image(image: AppAssets.image(target.imageAsset), fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(child: Image(image: AppAssets.image(target.pictureAsset), height: 100, fit: BoxFit.contain)),
        ]),
      );

  Widget _findMode({required bool soundMode}) {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(feedback, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 10),
        _targetBanner(),
        const SizedBox(height: 14),
        if (soundMode) BigRoundButton(label: L.v('අකුර අහමු'), icon: Icons.volume_up_rounded, onTap: () async {
          await AudioService.instance.playAsset(AudioAssets.tap);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('අකුර: ${target.letter}', 'எழுத்து: ${target.letter}', 'Letter: ${target.letter}')), duration: const Duration(seconds: 1)));
          }
        }, color: widget.module.color),
        const SizedBox(height: 12),
        _letterGrid(choices),
      ]),
    );
  }

  Widget _pictureMatchMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text('${target.letter} - ${L.v(target.pictureWordSi)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 12),
        ImageCard(asset: target.pictureAsset, label: L.v(target.pictureWordSi), color: widget.module.color),
        const SizedBox(height: 14),
        _letterGrid(choices),
      ]),
    );
  }

  Widget _shadowMode() {
    final cards = [target, target, ...choices.where((l) => l.letter != target.letter).take(2)]..shuffle(Random(widget.activity.id.hashCode));
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('එකම අකුර ගළපමු'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 10),
        _targetBanner(),
        const SizedBox(height: 14),
        _letterGrid(cards),
      ]),
    );
  }

  Widget _oddMode() {
    final odd = target;
    final repeated = AppContent.letters.firstWhere((l) => l.letter != target.letter);
    final cards = [repeated, repeated, repeated, odd]..shuffle(Random(widget.activity.id.hashCode));
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('වෙනස් අකුර හොයමු'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 14),
        _letterGrid(cards),
      ]),
    );
  }

  Future<void> _chooseLetterMemory(int index) async {
    if (openLetterMemory.contains(index) || matchedLetters.contains(memoryLetters[index].letter)) return;
    setState(() => openLetterMemory.add(index));
    if (openLetterMemory.length < 2) return;
    attempts++;
    final firstIndex = openLetterMemory[0];
    final secondIndex = openLetterMemory[1];
    final ok = memoryLetters[firstIndex].letter == memoryLetters[secondIndex].letter;
    if (ok) {
      setState(() {
        matchedLetters.add(memoryLetters[index].letter);
        openLetterMemory.clear();
        celebrate = true;
        feedback = L.v('හරි, එකම අකුරු දෙක.');
      });
      await reward(true);
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: true, attempts: attempts, replays: 0, outcome: 'letter_memory_${memoryLetters[index].letter}');
    } else {
      setState(() {
        celebrate = false;
        feedback = L.v('කමක් නැහැ. ආයෙත් අකුරු දෙක බලමු.');
      });
      await reward(false);
      await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: false, attempts: attempts, replays: 0, outcome: 'letter_memory_retry');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(openLetterMemory.clear);
    }
  }

  Widget _letterMemoryMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('අකුරු කාඩ් දෙකක් විවෘත කර එකම අකුරු දෙක හොයමු.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: .9,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(memoryLetters.length, (index) {
            final letter = memoryLetters[index];
            final visible = openLetterMemory.contains(index) || matchedLetters.contains(letter.letter);
            return InkWell(
              onTap: () => _chooseLetterMemory(index),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(24), border: Border.all(color: matchedLetters.contains(letter.letter) ? widget.module.color : Colors.white, width: 4)),
                child: visible ? Image(image: AppAssets.image(letter.imageAsset), fit: BoxFit.contain) : Image(image: AppAssets.image(ImgAssets.animalsPanda), fit: BoxFit.contain),
              ),
            );
          }),
        ),
      ]),
    );
  }

  Widget _letterPictureDragMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('රූපය බලලා මුල් අකුර ඇද දමමු.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 12),
        DragTarget<LetterItem>(
          onAcceptWithDetails: (details) => _choose(details.data),
          builder: (context, candidates, rejected) => FrostedCard(
            padding: const EdgeInsets.all(14),
            color: candidates.isNotEmpty ? widget.module.color.withOpacity(.20) : null,
            child: Column(children: [
              Image(image: AppAssets.image(target.pictureAsset), height: 170, fit: BoxFit.contain),
              const SizedBox(height: 8),
              Text(L.v(target.pictureWordSi), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.ink)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: .95,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: choices.map((letter) => Draggable<LetterItem>(
            data: letter,
            feedback: Material(color: Colors.transparent, child: SizedBox(width: 110, height: 110, child: Image(image: AppAssets.image(letter.imageAsset), fit: BoxFit.contain))),
            childWhenDragging: Opacity(opacity: .35, child: _SmallLetterCard(letter: letter, color: widget.module.color)),
            child: _SmallLetterCard(letter: letter, color: widget.module.color, onTap: () => _choose(letter)),
          )).toList(),
        ),
      ]),
    );
  }

  Widget _letterGrid(List<LetterItem> items) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: items.map((letter) => InkWell(
            onTap: () => _choose(letter),
            borderRadius: BorderRadius.circular(28),
            child: Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(28), border: Border.all(color: widget.module.color.withOpacity(.6), width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 12, offset: const Offset(0, 6))]),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Expanded(child: Image(image: AppAssets.image(letter.imageAsset), fit: BoxFit.contain)),
                const SizedBox(height: 4),
                Text(letter.letter, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 30, color: widget.module.color)),
              ]),
            ),
          )).toList(),
    );
  }
}


class _SmallLetterCard extends StatelessWidget {
  const _SmallLetterCard({required this.letter, required this.color, this.onTap});
  final LetterItem letter;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(24), border: Border.all(color: color.withOpacity(.55), width: 3)),
        child: Image(image: AppAssets.image(letter.imageAsset), fit: BoxFit.contain),
      ),
    );
  }
}

class MyNameActivityPage extends StatefulWidget {
  const MyNameActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<MyNameActivityPage> createState() => _MyNameActivityPageState();
}

class _MyNameActivityPageState extends State<MyNameActivityPage> with ActivityEvidenceMixin {
  final selected = <String>[];
  late List<String> shuffledLetters;
  int stickerCount = 0;
  int attempts = 0;
  bool celebrate = false;

  String get childName => EvidenceService.instance.childName;
  List<String> get letters => childName.characters.where((c) => c.trim().isNotEmpty).toList();

  @override
  void initState() {
    super.initState();
    shuffledLetters = List<String>.from(letters)..shuffle(Random(widget.activity.id.hashCode));
  }

  Future<void> _record(bool ok, String outcome) async {
    attempts++;
    setState(() => celebrate = ok);
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: 0, outcome: outcome, note: outcome);
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.activity.id;
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: Colors.white.withOpacity(.93), borderRadius: BorderRadius.circular(34), border: Border.all(color: widget.module.color, width: 4)),
          child: Column(children: [
            Image(image: AppAssets.image(ImgAssets.screensMyName), height: 120, fit: BoxFit.contain),
            Text(childName, textAlign: TextAlign.center, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900, color: widget.module.color)),
            const SizedBox(height: 8),
            Text(List.generate(stickerCount, (_) => '⭐').join(' '), style: const TextStyle(fontSize: 28)),
          ]),
        ),
        const SizedBox(height: 16),
        if (id.contains('build'))
          _buildNameMode()
        else if (id.contains('family'))
          _familyLabelMode()
        else if (id.contains('find'))
          _findNameMode()
        else
          _simpleNameMode(),
      ]),
    );
  }

  Widget _buildNameMode() {
    return Column(children: [
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: shuffledLetters.map((l) => ActionChip(label: Text(l, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)), onPressed: () => setState(() => selected.add(l)))).toList()),
      const SizedBox(height: 12),
      Text(selected.join(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
        BigRoundButton(label: L.v('නම බලමු'), icon: Icons.check_rounded, onTap: () => _record(selected.join() == childName.replaceAll(' ', ''), selected.join()), color: Colors.green),
        BigRoundButton(label: L.v('නැවත'), icon: Icons.refresh_rounded, onTap: () => setState(selected.clear), color: Colors.blueGrey),
      ]),
    ]);
  }

  Widget _findNameMode() {
    final names = [childName, L.v('අම්මා'), L.v('තාත්තා'), L.v('පොත')]..shuffle(Random(widget.activity.id.hashCode));
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.15,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: names.map((name) => InkWell(
            onTap: () => _record(name == childName, name),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white.withOpacity(.95), borderRadius: BorderRadius.circular(24), border: Border.all(color: widget.module.color, width: 3)),
              child: Text(name, textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: widget.module.color)),
            ),
          )).toList(),
    );
  }

  Widget _familyLabelMode() {
    final family = ['mother', 'father', 'younger_sister', 'younger_brother']
        .map((id) => AppContent.pictureItems.firstWhere((p) => p.id == id, orElse: () => AppContent.pictureItems.firstWhere((p) => p.category == 'family')))
        .toList();
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: .95,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: family.map((item) => ImageCard(asset: item.imageAsset, label: L.v(item.labelSi), color: widget.module.color, onTap: () => _record(true, item.id))).toList(),
    );
  }

  Widget _simpleNameMode() {
    return Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
      BigRoundButton(label: L.v('මගේ නම'), icon: Icons.badge_rounded, onTap: () => _record(true, 'name_recognition_attempt'), color: widget.module.color),
      BigRoundButton(label: "${L.v('පළමු අකුර')}: ${letters.isEmpty ? '' : letters.first}", icon: Icons.looks_one_rounded, onTap: () => _record(true, 'first_letter_identified'), color: Colors.deepPurple),
      BigRoundButton(label: L.v('සැරසිලි දමමු'), icon: Icons.star_rounded, onTap: () { setState(() => stickerCount++); _record(true, 'decoration_saved'); }, color: Colors.orange),
    ]);
  }
}

class WordPictureActivityPage extends StatefulWidget {
  const WordPictureActivityPage({super.key, required this.module, required this.activity, required this.level});
  final LearningModule module;
  final LearningActivity activity;
  final AgeLevel level;

  @override
  State<WordPictureActivityPage> createState() => _WordPictureActivityPageState();
}

class _WordPictureActivityPageState extends State<WordPictureActivityPage> with ActivityEvidenceMixin {
  late List<_WordPicturePair> pairs;
  late _WordPicturePair target;
  late List<_WordMemoryCard> memoryCards;
  final List<int> openMemory = [];
  final Set<String> matched = {};
  int attempts = 0;
  int replays = 0;
  bool celebrate = false;
  String feedback = L.v('වචනය රූපයට ගළපමු.');

  bool get isListenMode => widget.activity.id.contains('listen');
  bool get isMemoryMode => widget.activity.id.contains('memory');

  @override
  void initState() {
    super.initState();
    pairs = _pairsFor(widget.activity.id);
    pairs.shuffle(Random(widget.activity.id.hashCode));
    target = pairs.first;
    final base = pairs.take(widget.level == AgeLevel.nursery ? 2 : 3).toList();
    memoryCards = [
      for (final pair in base) ...[
        _WordMemoryCard(pair, true),
        _WordMemoryCard(pair, false),
      ]
    ]..shuffle(Random(widget.activity.id.hashCode + 92));
  }

  List<_WordPicturePair> _pairsFor(String id) {
    PictureItem item(String itemId) => AppContent.pictureItems.firstWhere((p) => p.id == itemId);
    final basic = [
      _WordPicturePair('අඹ', item('mango'), AudioAssets.tap),
      _WordPicturePair('පොත', item('book'), AudioAssets.pageTurn),
      _WordPicturePair('කුරුල්ලා', item('bird'), AudioAssets.birdChirp),
      _WordPicturePair('මල', item('flower'), AudioAssets.tap),
    ];
    final market = [
      _WordPicturePair('අඹ', item('mango'), AudioAssets.tap),
      _WordPicturePair('කෙසෙල්', item('banana'), AudioAssets.tap),
      _WordPicturePair('ඇපල්', item('apple'), AudioAssets.tap),
      _WordPicturePair('දොඩම්', item('orange'), AudioAssets.tap),
    ];
    final home = [
      _WordPicturePair('දොර', item('knock'), AudioAssets.doorKnock),
      _WordPicturePair('පිටුව', item('page'), AudioAssets.pageTurn),
      _WordPicturePair('බෝතලය', item('bottle_tap'), AudioAssets.tap),
      _WordPicturePair('මේසය', item('table_tap'), AudioAssets.tap),
    ];
    final animals = [
      _WordPicturePair('බල්ලා', item('dog'), AudioAssets.dogBark),
      _WordPicturePair('බළලා', item('cat'), AudioAssets.catMeow),
      _WordPicturePair('ගවයා', item('cow'), AudioAssets.cowMoo),
      _WordPicturePair('කුරුල්ලා', item('bird'), AudioAssets.birdChirp),
      _WordPicturePair('තාරාවා', item('duck'), AudioAssets.duckQuack),
      _WordPicturePair('සිංහයා', item('lion'), AudioAssets.lionRoar),
    ];
    if (id.contains('memory')) return animals;
    if (id.contains('market')) return market;
    if (id.contains('home')) return home;
    return basic;
  }

  Future<void> _playWord(_WordPicturePair pair) async {
    setState(() => replays++);
    await AudioService.instance.playAsset(pair.audioAsset);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('වචනය: ${pair.word}', 'சொல்: ${L.v(pair.word)}', 'Word: ${pair.word}')), duration: const Duration(seconds: 1)));
    }
  }

  Future<void> _record(bool ok, String outcome, {String? note}) async {
    attempts++;
    setState(() {
      celebrate = ok;
      feedback = ok ? L.v('හොඳයි, වචනයට රූපය ගැළපුණා.') : L.v('කමක් නැහැ. ආයෙත් බලමු.');
    });
    await reward(ok);
    await saveEvidence(module: widget.module, activity: widget.activity, level: widget.level, correct: ok, attempts: attempts, replays: replays, outcome: outcome, note: note);
  }

  Future<void> _drop(_WordPicturePair pair) async {
    await _record(pair.word == target.word, L.v(pair.word), note: pair.word == target.word ? 'word_picture_match_accuracy' : 'wrong_option_type:${pair.word}');
  }

  Future<void> _chooseWord(_WordPicturePair pair) async {
    await _record(pair.word == target.word, L.v(pair.word), note: pair.word == target.word ? 'listen_choose_accuracy' : 'wrong_option_type:${pair.word}');
  }

  Future<void> _chooseMemory(int index) async {
    if (openMemory.contains(index) || matched.contains(memoryCards[index].pair.word)) return;
    setState(() => openMemory.add(index));
    if (openMemory.length < 2) return;

    final a = memoryCards[openMemory[0]];
    final b = memoryCards[openMemory[1]];
    final ok = a.pair.word == b.pair.word && a.isWord != b.isWord;
    if (ok) {
      setState(() {
        matched.add(a.pair.word);
        openMemory.clear();
      });
      await _record(true, 'word_memory_${a.pair.word}', note: 'word_picture_memory_pair_completed');
    } else {
      await _record(false, 'word_memory_retry', note: 'support_needed_or_wrong_pair');
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(openMemory.clear);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isMemoryMode) return _memoryMode();
    if (isListenMode) return _listenChooseMode();
    return _matchMode();
  }

  Widget _matchMode() {
    final choices = pairs.take(widget.level.choiceCount).toList();
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(feedback, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Draggable<_WordPicturePair>(
            data: target,
            feedback: Material(color: Colors.transparent, child: _WordTile(word: L.v(target.word), color: widget.module.color)),
            childWhenDragging: Opacity(opacity: .35, child: _WordTile(word: L.v(target.word), color: widget.module.color)),
            child: _WordTile(word: L.v(target.word), color: widget.module.color),
          ),
          const SizedBox(width: 12),
          CircleIconButton(icon: Icons.volume_up_rounded, color: widget.module.color, onTap: () => _playWord(target)),
        ]),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: .92,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: choices.map((pair) => DragTarget<_WordPicturePair>(
                builder: (context, candidates, rejected) => ImageCard(
                  asset: pair.picture.imageAsset,
                  label: L.v(pair.picture.labelSi),
                  selected: candidates.isNotEmpty || (celebrate && pair.word == target.word),
                  color: widget.module.color,
                  onTap: () => _drop(pair),
                ),
                onAcceptWithDetails: (_) => _drop(pair),
              )).toList(),
        ),
      ]),
    );
  }

  Widget _listenChooseMode() {
    final choices = pairs.take(widget.level == AgeLevel.nursery ? 2 : 4).toList();
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('වචනය අහලා හරි වචනය තෝරමු.'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        ImageCard(asset: target.picture.imageAsset, label: L.v(target.picture.labelSi), color: widget.module.color),
        const SizedBox(height: 12),
        BigRoundButton(label: L.v('වචනය අහමු'), icon: Icons.volume_up_rounded, onTap: () => _playWord(target), color: widget.module.color),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: choices.map((pair) => InkWell(
          onTap: () => _chooseWord(pair),
          borderRadius: BorderRadius.circular(24),
          child: _WordTile(word: L.v(pair.word), color: pair.word == target.word && celebrate ? Colors.green : widget.module.color),
        )).toList()),
      ]),
    );
  }

  Widget _memoryMode() {
    return ActivityShell(
      module: widget.module,
      activity: widget.activity,
      celebrate: celebrate,
      child: Column(children: [
        Text(L.v('වචන කාඩ් සහ රූප කාඩ් යුගල් ගළපමු.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink)),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(memoryCards.length, (index) {
            final card = memoryCards[index];
            final visible = openMemory.contains(index) || matched.contains(card.pair.word);
            if (!visible) {
              return ImageCard(asset: ImgAssets.animalsPanda, label: L.v('මතක කාඩ්'), onTap: () => _chooseMemory(index), color: widget.module.color, showLabel: false);
            }
            if (card.isWord) {
              return InkWell(onTap: () => _chooseMemory(index), borderRadius: BorderRadius.circular(28), child: Center(child: _WordTile(word: L.v(card.pair.word), color: widget.module.color)));
            }
            return ImageCard(asset: card.pair.picture.imageAsset, label: L.v(card.pair.picture.labelSi), onTap: () => _chooseMemory(index), selected: matched.contains(card.pair.word), color: widget.module.color);
          }),
        ),
      ]),
    );
  }
}

class _WordPicturePair {
  const _WordPicturePair(this.word, this.picture, this.audioAsset);
  final String word;
  final PictureItem picture;
  final String audioAsset;
}

class _WordMemoryCard {
  const _WordMemoryCard(this.pair, this.isWord);
  final _WordPicturePair pair;
  final bool isWord;
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.word, required this.color});
  final String word;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: color.withOpacity(.28), blurRadius: 16)]),
      child: Text(word, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
    );
  }
}
