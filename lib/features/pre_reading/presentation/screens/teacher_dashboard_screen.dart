import 'package:flutter/material.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/datasources/app_content.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/localization/app_localizer.dart';
import 'package:early_learning_flutter_app/features/pre_reading/core/audio/audio_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/data/repositories/evidence_service.dart';
import 'package:early_learning_flutter_app/features/pre_reading/domain/entities/app_models.dart';
import 'package:early_learning_flutter_app/features/pre_reading/presentation/widgets/common_widgets.dart';

// class TeacherDashboardScreen extends StatefulWidget {
//   const TeacherDashboardScreen({super.key});

//   @override
//   State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
// }

// class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
//   late LearningModule selectedModule;
//   late LetterItem selectedLetter;
//   final noteController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     selectedModule = AppContent.modules.first;
//     selectedLetter = AppContent.letters.first;
//   }

//   @override
//   void dispose() {
//     noteController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveObservation() async {
//     final text = noteController.text.trim();
//     if (text.isEmpty) return;
//     await EvidenceService.instance.add(EvidenceEvent(
//       moduleId: selectedModule.id,
//       activityId: 'teacher_observation',
//       skillArea: 'Teacher observation',
//       outcome: text,
//       correct: true,
//       attempts: 1,
//       replays: 0,
//       level: EvidenceService.instance.selectedLevel ?? AgeLevel.nursery,
//       timestamp: DateTime.now(),
//       note: 'weekly_sound_group:${selectedModule.titleSi}; weekly_letter:${selectedLetter.letter}; teacher_observation',
//     ));
//     noteController.clear();
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('Teacher note saved', 'ஆசிரியர் குறிப்பு சேமிக்கப்பட்டது'))));
//       setState(() {});
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final service = EvidenceService.instance;
//     final skillAreas = AppContent.modules.expand((m) => m.activities.map((a) => a.skillArea)).toSet().toList()..sort();
//     final voiceEvents = service.events.where((e) => e.activityId.contains('tell') || e.outcome.contains('voice_recording')).toList().reversed.take(6).toList();
//     return GradientScaffold(
//       appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('Teacher Dashboard', 'ஆசிரியர் அறிக்கை'), style: const TextStyle(fontWeight: FontWeight.w900))),
//       child: AnimatedBuilder(
//         animation: service,
//         builder: (context, _) => ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             MascotHeader(
//               title: L.pick('${service.childName} - Progress Evidence', '${service.childName} - முன்னேற்ற பதிவு'),
//               subtitle: L.pick('Emerging, Developing, Achieved, Extending status hidden inside play', 'விளையாட்டின் மூலம் முன்னேற்ற நிலை பதிவாகும்'),
//             ),
//             Row(children: [
//               Expanded(child: _StatCard(label: L.pick('Evidence', 'பதிவுகள்'), value: '${service.events.length}', icon: Icons.analytics_rounded, color: Colors.blue)),
//               const SizedBox(width: 12),
//               Expanded(child: _StatCard(label: L.pick('Correct', 'சரி'), value: '${service.events.where((e) => e.correct).length}', icon: Icons.check_circle_rounded, color: Colors.green)),
//             ]),
//             const SizedBox(height: 16),
//             _TeacherActionPanel(
//               selectedModule: selectedModule,
//               selectedLetter: selectedLetter,
//               noteController: noteController,
//               onModuleChanged: (m) => setState(() => selectedModule = m),
//               onLetterChanged: (l) => setState(() => selectedLetter = l),
//               onSave: _saveObservation,
//             ),
//             const SizedBox(height: 16),
//             Text(L.pick('Skill Evidence', 'திறன் பதிவுகள்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
//             const SizedBox(height: 8),
//             ...skillAreas.map((skill) {
//               final status = service.statusForSkill(skill);
//               final acc = service.accuracyForSkill(skill);
//               return Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(14),
//                   child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//                     Row(children: [
//                       Expanded(child: Text(_teacherSkillLabel(skill), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
//                       Chip(label: Text(status), backgroundColor: _statusColor(status).withOpacity(.18), side: BorderSide(color: _statusColor(status))),
//                     ]),
//                     const SizedBox(height: 6),
//                     LinearProgressIndicator(value: acc, minHeight: 12, borderRadius: BorderRadius.circular(12), backgroundColor: Colors.white, color: _statusColor(status)),
//                   ]),
//                 ),
//               );
//             }),
//             const SizedBox(height: 18),
//             Text(L.pick('Child Voice / Portfolio Evidence', 'குழந்தை குரல் / Portfolio பதிவு'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
//             if (voiceEvents.isEmpty)
//               Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(L.pick('No story narration recorded yet.', 'இன்னும் கதை குரல் பதிவு இல்லை.'), style: const TextStyle(fontWeight: FontWeight.w700))))
//             else
//               ...voiceEvents.map((e) => ListTile(
//                     leading: IconButton(
//                       icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.teal),
//                       onPressed: e.note == null ? null : () => AudioService.instance.playDeviceFile(e.note!),
//                     ),
//                     title: Text(e.outcome, style: const TextStyle(fontWeight: FontWeight.w800)),
//                     subtitle: Text('${e.skillArea}\n${e.note ?? ''}'),
//                     isThreeLine: true,
//                   )),
//             const SizedBox(height: 18),
//             Text(L.pick('Recent Evidence', 'சமீபத்திய பதிவுகள்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
//             ...service.events.reversed.take(12).map((e) => ListTile(
//                   leading: Icon(e.correct ? Icons.star_rounded : Icons.refresh_rounded, color: e.correct ? Colors.orange : Colors.blueGrey),
//                   title: Text(e.outcome, style: const TextStyle(fontWeight: FontWeight.w800)),
//                   subtitle: Text('${_teacherSkillLabel(e.skillArea)} • attempts ${e.attempts} • replays ${e.replays}\n${e.note ?? e.timestamp.toString()}'),
//                   isThreeLine: true,
//                 )),
//             const SizedBox(height: 12),
//             OutlinedButton.icon(onPressed: service.clear, icon: const Icon(Icons.delete_sweep_rounded), label: Text(L.pick('Clear Evidence', 'பதிவுகளை நீக்கு'))),
//           ],
//         ),
//       ),
//     );
//   }

//   String _teacherSkillLabel(String skill) => L.pick(skill, skill);

//   Color _statusColor(String status) => switch (status) {
//         'Extending' => Colors.purple,
//         'Achieved' => Colors.green,
//         'Developing' => Colors.orange,
//         _ => Colors.blueGrey,
//       };
// }

// class _TeacherActionPanel extends StatelessWidget {
//   const _TeacherActionPanel({
//     required this.selectedModule,
//     required this.selectedLetter,
//     required this.noteController,
//     required this.onModuleChanged,
//     required this.onLetterChanged,
//     required this.onSave,
//   });

//   final LearningModule selectedModule;
//   final LetterItem selectedLetter;
//   final TextEditingController noteController;
//   final ValueChanged<LearningModule> onModuleChanged;
//   final ValueChanged<LetterItem> onLetterChanged;
//   final VoidCallback onSave;

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Text(L.pick('Teacher Planning Actions', 'ஆசிரியர் திட்டமிடல்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
//           const SizedBox(height: 10),
//           DropdownButtonFormField<LearningModule>(
//             value: selectedModule,
//             decoration: InputDecoration(labelText: L.pick('Weekly sound / function group', 'வார ஒலி / செயல்பாட்டு குழு')),
//             items: AppContent.modules.map((m) => DropdownMenuItem(value: m, child: Text('${m.number}. ${L.v(m.titleSi)}'))).toList(),
//             onChanged: (m) { if (m != null) onModuleChanged(m); },
//           ),
//           const SizedBox(height: 10),
//           DropdownButtonFormField<LetterItem>(
//             value: selectedLetter,
//             decoration: InputDecoration(labelText: L.pick('Weekly selected Sinhala letter', 'வாரத் தேர்ந்தெடுத்த எழுத்து')),
//             items: AppContent.letters.map((l) => DropdownMenuItem(value: l, child: Text('${l.letter} - ${L.v(l.pictureWordSi)}'))).toList(),
//             onChanged: (l) { if (l != null) onLetterChanged(l); },
//           ),
//           const SizedBox(height: 10),
//           TextField(
//             controller: noteController,
//             minLines: 2,
//             maxLines: 4,
//             decoration: InputDecoration(
//               labelText: L.pick('Observation note', 'கவனிப்பு குறிப்பு'),
//               hintText: L.pick('Example: recognises අ and ම with support', 'உதா: உதவியுடன் எழுத்தை அடையாளம் காண்கிறார்'),
//               border: const OutlineInputBorder(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: onSave, icon: const Icon(Icons.save_rounded), label: Text(L.pick('Save teacher note', 'குறிப்பை சேமி')))),
//         ]),
//       ),
//     );
//   }
// }

// class _StatCard extends StatelessWidget {
//   const _StatCard({required this.label, required this.value, required this.icon, required this.color});
//   final String label;
//   final String value;
//   final IconData icon;
//   final Color color;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.white, width: 3)),
//       child: Column(children: [Icon(icon, size: 40, color: color), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, color: color)), Text(label, style: const TextStyle(fontWeight: FontWeight.w800))]),
//     );
//   }
// }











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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.pick('Teacher note saved', 'ஆசிரியர் குறிப்பு சேமிக்கப்பட்டது'))));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = EvidenceService.instance;
    final skillAreas = AppContent.modules.expand((m) => m.activities.map((a) => a.skillArea)).toSet().toList()..sort();
    final voiceEvents = service.events.where((e) => e.activityId.contains('tell') || e.outcome.contains('voice_recording')).toList().reversed.take(6).toList();
    return GradientScaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: Text(L.pick('Teacher Dashboard', 'ஆசிரியர் அறிக்கை'), style: const TextStyle(fontWeight: FontWeight.w900))),
      child: AnimatedBuilder(
        animation: service,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            MascotHeader(
              title: L.pick('${service.childName} - Progress Evidence', '${service.childName} - முன்னேற்ற பதிவு'),
              subtitle: L.pick('Emerging, Developing, Achieved, Extending status hidden inside play', 'விளையாட்டின் மூலம் முன்னேற்ற நிலை பதிவாகும்'),
            ),
            Row(children: [
              Expanded(child: _StatCard(label: L.pick('Evidence', 'பதிவுகள்'), value: '${service.events.length}', icon: Icons.analytics_rounded, color: Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: L.pick('Correct', 'சரி'), value: '${service.events.where((e) => e.correct).length}', icon: Icons.check_circle_rounded, color: Colors.green)),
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
            Text(L.pick('Skill Evidence', 'திறன் பதிவுகள்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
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
            Text(L.pick('Child Voice / Portfolio Evidence', 'குழந்தை குரல் / Portfolio பதிவு'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            if (voiceEvents.isEmpty)
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(L.pick('No story narration recorded yet.', 'இன்னும் கதை குரல் பதிவு இல்லை.'), style: const TextStyle(fontWeight: FontWeight.w700))))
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
            Text(L.pick('Recent Evidence', 'சமீபத்திய பதிவுகள்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            ...service.events.reversed.take(12).map((e) => ListTile(
                  leading: Icon(e.correct ? Icons.star_rounded : Icons.refresh_rounded, color: e.correct ? Colors.orange : Colors.blueGrey),
                  title: Text(e.outcome, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${_teacherSkillLabel(e.skillArea)} • attempts ${e.attempts} • replays ${e.replays}\n${e.note ?? e.timestamp.toString()}'),
                  isThreeLine: true,
                )),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: service.clear, icon: const Icon(Icons.delete_sweep_rounded), label: Text(L.pick('Clear Evidence', 'பதிவுகளை நீக்கு'))),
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
          Text(L.pick('Teacher Planning Actions', 'ஆசிரியர் திட்டமிடல்'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          DropdownButtonFormField<LearningModule>(
            value: selectedModule,
            decoration: InputDecoration(labelText: L.pick('Weekly sound / function group', 'வார ஒலி / செயல்பாட்டு குழு')),
            items: AppContent.modules.map((m) => DropdownMenuItem(value: m, child: Text('${m.number}. ${L.v(m.titleSi)}'))).toList(),
            onChanged: (m) { if (m != null) onModuleChanged(m); },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<LetterItem>(
            value: selectedLetter,
            decoration: InputDecoration(labelText: L.pick('Weekly selected Sinhala letter', 'வாரத் தேர்ந்தெடுத்த எழுத்து')),
            items: AppContent.letters.map((l) => DropdownMenuItem(value: l, child: Text('${l.letter} - ${L.v(l.pictureWordSi)}'))).toList(),
            onChanged: (l) { if (l != null) onLetterChanged(l); },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noteController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: L.pick('Observation note', 'கவனிப்பு குறிப்பு'),
              hintText: L.pick('Example: recognises අ and ම with support', 'உதா: உதவியுடன் எழுத்தை அடையாளம் காண்கிறார்'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: onSave, icon: const Icon(Icons.save_rounded), label: Text(L.pick('Save teacher note', 'குறிப்பை சேமி')))),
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

