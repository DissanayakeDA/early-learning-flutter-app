import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/audio_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  late LearningModule selectedModule;
  late LetterItem selectedLetter;
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedModule = AppContent.modules.first;
    selectedLetter = AppContent.letters.first;
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> _saveObservation() async {
    final text = noteController.text.trim();
    if (text.isEmpty) return;
    await EvidenceService.instance.add(EvidenceEvent(
      moduleId: selectedModule.id,
      activityId: 'teacher_observation',
      skillArea: 'Teacher observation',
      outcome: text,
      correct: true,
      attempts: 1,
      replays: 0,
      level: EvidenceService.instance.selectedLevel ?? AgeLevel.nursery,
      timestamp: DateTime.now(),
      note: 'weekly_sound_group:${selectedModule.titleSi}; weekly_letter:${selectedLetter.letter}; teacher_observation',
    ));
    noteController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('ගුරු සටහන සුරැකිණි', 'ஆசிரியர் குறிப்பு சேமிக்கப்பட்டது', 'Teacher note saved'))));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = EvidenceService.instance;
    final skillAreas = AppContent.modules.expand((m) => m.activities.map((a) => a.skillArea)).toSet().toList()..sort();
    final voiceEvents = service.events.where((e) => e.activityId.contains('tell') || e.outcome.contains('voice_recording')).toList().reversed.take(6).toList();
    return GradientScaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('ගුරු උපකරණ පුවරුව', 'ஆசிரியர் அறிக்கை', 'Teacher Dashboard'), style: const TextStyle(fontWeight: FontWeight.w900))),
      child: AnimatedBuilder(
        animation: service,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            MascotHeader(
              title: L.pick('${service.childName} - ප්‍රගති සාක්ෂි', '${service.childName} - முன்னேற்ற பதிவு', '${service.childName} - Progress Evidence'),
              subtitle: L.pick('ක්‍රීඩාව තුළ සැඟවුණු ප්‍රගති තත්ත්වයන්', 'விளையாட்டின் மூலம் முன்னேற்ற நிலை பதிவாகும்', 'Emerging, Developing, Achieved, Extending status hidden inside play'),
            ),
            Row(children: [
              Expanded(child: _StatCard(label: L.pick('සාක්ෂි', 'பதிவுகள்', 'Evidence'), value: '${service.events.length}', icon: Icons.analytics_rounded, color: Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: L.pick('නිවැරදි', 'சரி', 'Correct'), value: '${service.events.where((e) => e.correct).length}', icon: Icons.check_circle_rounded, color: Colors.green)),
            ]),
            const SizedBox(height: 16),
            _TeacherActionPanel(
              selectedModule: selectedModule,
              selectedLetter: selectedLetter,
              noteController: noteController,
              onModuleChanged: (m) => setState(() => selectedModule = m),
              onLetterChanged: (l) => setState(() => selectedLetter = l),
              onSave: _saveObservation,
            ),
            const SizedBox(height: 16),
            Text(L.pick('ක්ශේත්‍ර ප්‍රගතිය', 'திறன் பதிவுகள்', 'Skill Evidence'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            ...skillAreas.map((skill) {
              final status = service.statusForSkill(skill);
              final acc = service.accuracyForSkill(skill);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(_teacherSkillLabel(skill), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
                      Chip(label: Text(status), backgroundColor: _statusColor(status).withOpacity(.18), side: BorderSide(color: _statusColor(status))),
                    ]),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: acc, minHeight: 12, borderRadius: BorderRadius.circular(12), backgroundColor: Colors.white, color: _statusColor(status)),
                  ]),
                ),
              );
            }),
            const SizedBox(height: 18),
            Text(L.pick('දරුවාගේ හඬ / Portfolio සාක්ෂි', 'குழந்தை குரல் / Portfolio பதிவு', 'Child Voice / Portfolio Evidence'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            if (voiceEvents.isEmpty)
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(L.pick('තවම කතා හඬ පටිගත කිරීම් කිසිවක් නැත.', 'இன்னும் கதை குரல் பதிவு இல்லை.', 'No story narration recorded yet.'), style: const TextStyle(fontWeight: FontWeight.w700))))
            else
              ...voiceEvents.map((e) => ListTile(
                    leading: IconButton(
                      icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.teal),
                      onPressed: e.note == null ? null : () => AudioService.instance.playDeviceFile(e.note!),
                    ),
                    title: Text(e.outcome, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${e.skillArea}\n${e.note ?? ''}'),
                    isThreeLine: true,
                  )),
            const SizedBox(height: 18),
            Text(L.pick('මෑත සාක්ෂි', 'சமீபத்திய பதிவுகள்', 'Recent Evidence'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            ...service.events.reversed.take(12).map((e) => ListTile(
                  leading: Icon(e.correct ? Icons.star_rounded : Icons.refresh_rounded, color: e.correct ? Colors.orange : Colors.blueGrey),
                  title: Text(e.outcome, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${_teacherSkillLabel(e.skillArea)} • attempts ${e.attempts} • replays ${e.replays}\n${e.note ?? e.timestamp.toString()}'),
                  isThreeLine: true,
                )),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: service.clear, icon: const Icon(Icons.delete_sweep_rounded), label: Text(L.pick('සාක්ෂි මකන්න', 'பதிவுகளை நீக்கு', 'Clear Evidence'))),
          ],
        ),
      ),
    );
  }

  String _teacherSkillLabel(String skill) => L.pick(skill, skill);

  Color _statusColor(String status) => switch (status) {
        'Extending' => Colors.purple,
        'Achieved' => Colors.green,
        'Developing' => Colors.orange,
        _ => Colors.blueGrey,
      };
}

class _TeacherActionPanel extends StatelessWidget {
  const _TeacherActionPanel({
    required this.selectedModule,
    required this.selectedLetter,
    required this.noteController,
    required this.onModuleChanged,
    required this.onLetterChanged,
    required this.onSave,
  });

  final LearningModule selectedModule;
  final LetterItem selectedLetter;
  final TextEditingController noteController;
  final ValueChanged<LearningModule> onModuleChanged;
  final ValueChanged<LetterItem> onLetterChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(L.pick('ගුරු සැලසුම් ක්‍රියාකාරකම්', 'ஆசிரியர் திட்டமிடல்', 'Teacher Planning Actions'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          DropdownButtonFormField<LearningModule>(
            value: selectedModule,
            decoration: InputDecoration(labelText: L.pick('සතිපතා ශබ්ද / ක්‍රියාකාරකම් සමූහය', 'வார ஒலி / செயல்பாட்டு குழு', 'Weekly sound / function group')),
            items: AppContent.modules.map((m) => DropdownMenuItem(value: m, child: Text('${m.number}. ${L.v(m.titleSi)}'))).toList(),
            onChanged: (m) { if (m != null) onModuleChanged(m); },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<LetterItem>(
            value: selectedLetter,
            decoration: InputDecoration(labelText: L.pick('සතිපතා තෝරාගත් සිංහල අකුර', 'வாரத் தேர்ந்தெடுத்த எழுத்து', 'Weekly selected Sinhala letter')),
            items: AppContent.letters.map((l) => DropdownMenuItem(value: l, child: Text('${l.letter} - ${L.v(l.pictureWordSi)}'))).toList(),
            onChanged: (l) { if (l != null) onLetterChanged(l); },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noteController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: L.pick('නිරීක්ෂණ සටහන', 'கவனிப்பு குறிப்பு', 'Observation note'),
              hintText: L.pick('උදා: උපකාර ඇතිව අ සහ ම හඳුනයි', 'உதா: உதவியுடன் எழுத்தை அடையாளம் காண்கிறார்', 'Example: recognises අ and ම with support'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: onSave, icon: const Icon(Icons.save_rounded), label: Text(L.pick('ගුරු සටහන සුරකින්න', 'குறிப்பை சேமி', 'Save teacher note')))),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.white, width: 3)),
      child: Column(children: [Icon(icon, size: 40, color: color), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, color: color)), Text(label, style: const TextStyle(fontWeight: FontWeight.w800))]),
    );
  }
}
