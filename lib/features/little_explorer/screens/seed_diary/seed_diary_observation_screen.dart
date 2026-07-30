import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/localization/localized_text.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../data/seed_diary_api_service.dart';
import '../../data/seed_diary_observation_model.dart';
import '../../models/explorer_activity.dart';
import '../../widgets/explorer_background.dart';
import '../../widgets/explorer_title_bar.dart';
import '../../widgets/seed_diary/seed_diary_option_card.dart';
import '../../widgets/seed_diary/seed_diary_ui_kit.dart';

const _heightNotes = ['small', 'medium', 'tall'];

String _heightNoteLabel(String value, String lang) {
  const labels = {
    'small': {'si': 'කුඩායි', 'ta': 'சிறியது', 'en': 'Small'},
    'medium': {'si': 'මධ්‍යම', 'ta': 'நடுத்தரம்', 'en': 'Medium'},
    'tall': {'si': 'උසයි', 'ta': 'உயரமானது', 'en': 'Tall'},
  };
  return labels[value]?[lang] ?? labels[value]!['si']!;
}

/// Later-day observation screen: pick one of the 3 daily-change options,
/// optionally add a note/leaf-count/height/photo, then save. Only reachable
/// from the calendar's "Add Today's Observation" action (hidden once today
/// already has a saved entry).
class SeedDiaryObservationScreen extends StatefulWidget {
  const SeedDiaryObservationScreen({
    required this.activity,
    required this.color,
    super.key,
  });

  final ExplorerActivity activity;
  final Color color;

  @override
  State<SeedDiaryObservationScreen> createState() =>
      _SeedDiaryObservationScreenState();
}

class _SeedDiaryObservationScreenState
    extends State<SeedDiaryObservationScreen> {
  String? _selectedKey;
  String? _heightNote;
  int? _leafCount;
  XFile? _photo;
  final _noteController = TextEditingController();
  bool _saving = false;
  String? _error;

  final _api = SeedDiaryApiService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SeedDiaryAudio.speak(
        siAudioPath: 'assets/audio/little_explorer/sinhala/today_change.wav',
        taText: 'இன்று செடியில் என்ன மாற்றம்?',
        enText: 'What changed in the plant today?',
      );
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _label(String si, String ta, String en) {
    switch (AppLanguageScope.code) {
      case 'ta':
        return ta;
      case 'en':
        return en;
      default:
        return si;
    }
  }

  List<Map<String, dynamic>> get _options =>
      List<Map<String, dynamic>>.from(widget.activity.data['options'] as List);

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      await SeedDiaryAudio.speak(
        siAudioPath: 'assets/audio/little_explorer/sinhala/image.wav',
        taText: 'செடியின் படத்தைச் சேர்க்கவும்.',
        enText: 'Add a photo of the plant.',
        waitForComplete: true,
      );
      final file =
          await ImagePicker().pickImage(source: source, imageQuality: 80);
      if (file != null && mounted) setState(() => _photo = file);
    } catch (_) {
      // Camera/gallery may be unavailable in this environment — evidence is
      // optional, so just leave the photo unset rather than showing an error.
    }
  }

  Future<void> _onSave() async {
    final selectedOption = _options.firstWhere(
      (o) => o['key'] == _selectedKey,
      orElse: () => const {},
    );
    if (selectedOption.isEmpty || _saving) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final auth = AuthService();
      final childId = await auth.activeChildId();
      if (childId == null) {
        throw const SeedDiaryException(
          'Please choose an active child profile first.',
        );
      }

      String? photoUrl;
      final photo = _photo;
      if (photo != null) {
        photoUrl = await _api.uploadPhoto(photo.path, photo.name);
      }

      final label = selectedOption['label'] as LocalizedText;
      final now = DateTime.now();

      final observation = SeedDiaryObservation(
        childId: childId,
        activityId: widget.activity.id,
        observationDate: DateTime(now.year, now.month, now.day),
        selectedOptionKey: selectedOption['key'] as String,
        selectedLabelSi: label.si,
        selectedLabelTa: label.ta ?? label.si,
        selectedLabelEn: label.en ?? label.si,
        selectedImageAsset: selectedOption['imageAsset'] as String,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        photoUrl: photoUrl,
        leafCount: _leafCount,
        heightNote: _heightNote,
      );

      await _api.saveObservation(observation);
      if (!mounted) return;
      await markSeedDiaryCompletedIfNeeded(widget.activity, context);
      if (!mounted) return;
      await _showSuccess();
    } on SeedDiaryException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSuccess() async {
    await SeedDiaryAudio.speak(
      siAudioPath: 'assets/audio/little_explorer/sinhala/very_good_saved.wav',
      taText: 'அருமை! இன்றைய கவனிப்பு சேமிக்கப்பட்டது.',
      enText: "Great! Today's observation is saved.",
    );
    if (!mounted) return;
    await showSeedDiarySuccessDialog(
      context,
      message: _label(
        'නියමයි! අද නිරීක්ෂණය සුරක්ෂිතයි.',
        'அருமை! இன்றைய கவனிப்பு சேமிக்கப்பட்டது.',
        "Great! Today's observation is saved.",
      ),
      actions: [
        SeedDiaryPrimaryButton(
          color: widget.color,
          label: _label(
              'කැලැන්ඩරය බලන්න', 'நாட்காட்டியை பார்க்கவும்', 'View Calendar'),
          onTap: () {
            SeedDiaryAudio.speak(
              siAudioPath:
                  'assets/audio/little_explorer/sinhala/see_calendar.wav',
              taText: 'நாட்காட்டியைப் பார்க்கவும்.',
              enText: 'View the calendar.',
            );
            Navigator.of(context).pop();
            Navigator.of(context).pop(true);
          },
        ),
        SeedDiaryPrimaryButton(
          color: Colors.grey.shade500,
          label: _label('නැවත පැළය බලන්න', 'மீண்டும் செடியைப் பார்ப்போம்',
              'Check Again Later'),
          onTap: () {
            SeedDiaryAudio.speak(
              siAudioPath:
                  'assets/audio/little_explorer/sinhala/see_plant_again.wav',
              taText: 'மீண்டும் செடியைப் பார்ப்போம்.',
              enText: 'Check the plant again later.',
            );
            Navigator.of(context).pop();
            Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final lang = AppLanguageScope.code;

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: ExplorerBackButton(color: color),
        title: ExplorerTitlePill(
          text: _label('අද වෙනස', 'இன்றைய மாற்றம்', "Today's change"),
          color: color,
          decoration: '🌿',
        ),
        actions: [
          ExplorerCloseButton(
            color: color,
            onTap: () => closeSeedDiaryFlow(context),
          ),
        ],
      ),
      body: ExplorerBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  _label(
                    'අද පැළයේ වෙනස කුමක්ද?',
                    'இன்று செடியில் என்ன மாற்றம்?',
                    'What changed in the plant today?',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF33433C),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 220,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: _options.map((option) {
                      final label =
                          (option['label'] as LocalizedText).of(context);
                      return SizedBox(
                        width: 175,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: SeedDiaryOptionCard(
                            label: label,
                            imageAsset: option['imageAsset'] as String?,
                            imageSize: 130,
                            selected: _selectedKey == option['key'],
                            color: color,
                            onTap: () => setState(
                                () => _selectedKey = option['key'] as String),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                _EvidenceForm(
                  color: color,
                  noteController: _noteController,
                  leafCount: _leafCount,
                  onLeafCountChanged: (v) => setState(() => _leafCount = v),
                  heightNote: _heightNote,
                  onHeightNoteChanged: (v) => setState(() => _heightNote = v),
                  photo: _photo,
                  onPickPhoto: _pickPhoto,
                  onRemovePhoto: () => setState(() => _photo = null),
                  lang: lang,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 22),
                SeedDiaryPrimaryButton(
                  color: color,
                  label: _label(
                    'නිරීක්ෂණය සුරකින්න',
                    'கவனிப்பை சேமிக்கவும்',
                    'Save Observation',
                  ),
                  enabled: _selectedKey != null,
                  loading: _saving,
                  onTap: _onSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidenceForm extends StatelessWidget {
  const _EvidenceForm({
    required this.color,
    required this.noteController,
    required this.leafCount,
    required this.onLeafCountChanged,
    required this.heightNote,
    required this.onHeightNoteChanged,
    required this.photo,
    required this.onPickPhoto,
    required this.onRemovePhoto,
    required this.lang,
  });

  final Color color;
  final TextEditingController noteController;
  final int? leafCount;
  final ValueChanged<int?> onLeafCountChanged;
  final String? heightNote;
  final ValueChanged<String?> onHeightNoteChanged;
  final XFile? photo;
  final ValueChanged<ImageSource> onPickPhoto;
  final VoidCallback onRemovePhoto;
  final String lang;

  String _label(String si, String ta, String en) {
    switch (lang) {
      case 'ta':
        return ta;
      case 'en':
        return en;
      default:
        return si;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SeedDiaryCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _label(
                'විස්තර එකතු කරන්න (විකල්ප)',
                'விவரங்களைச் சேர்க்கவும் (விருப்பம்)',
                'Add details (optional)'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const SizedBox(height: 14),

          // Note
          TextField(
            controller: noteController,
            maxLength: 300,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: _label('සටහනක්...', 'குறிப்பு...', 'A short note...'),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Leaf count stepper
          Row(
            children: [
              Text(_label('කොළ ගණන', 'இலைகளின் எண்ணிக்கை', 'Leaf count'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              _StepperButton(
                icon: Icons.remove_rounded,
                color: color,
                onTap: leafCount == null || leafCount! <= 0
                    ? null
                    : () => onLeafCountChanged(leafCount! - 1),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${leafCount ?? 0}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
              _StepperButton(
                icon: Icons.add_rounded,
                color: color,
                onTap: () => onLeafCountChanged((leafCount ?? 0) + 1),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Height note chips
          Text(_label('උස', 'உயரம்', 'Height'),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _heightNotes.map((value) {
              final selected = heightNote == value;
              return ChoiceChip(
                label: Text(_heightNoteLabel(value, lang)),
                selected: selected,
                onSelected: (_) => onHeightNoteChanged(selected ? null : value),
                selectedColor: color.withValues(alpha: 0.25),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Photo
          Text(
            _label(
              'අද මගේ පැළයේ ඡායාරූපයක් එක් කරන්න',
              'இன்று என் செடியின் படத்தைச் சேர்க்கவும்',
              'Add a photo of my plant today',
            ),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            _label(
              'මෙය කැලැන්ඩරයේ අද දිනයේ පෙන්වයි (විකල්ප).',
              'இது நாள்காட்டியில் இன்றைய தேதியில் தோன்றும் (விருப்பம்).',
              'This will appear on today\'s calendar entry (optional).',
            ),
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 8),
          if (photo != null)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(File(photo!.path),
                      width: 190, height: 190, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: onRemovePhoto,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                _PhotoSourceButton(
                  icon: Icons.photo_camera_rounded,
                  label: _label('කැමරාව', 'கேமரா', 'Camera'),
                  color: color,
                  onTap: () => onPickPhoto(ImageSource.camera),
                ),
                const SizedBox(width: 10),
                _PhotoSourceButton(
                  icon: Icons.photo_library_rounded,
                  label: _label('ගැලරිය', 'கேலரி', 'Gallery'),
                  color: color,
                  onTap: () => onPickPhoto(ImageSource.gallery),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.color, this.onTap});

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.15) : Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: active ? color : Colors.grey),
      ),
    );
  }
}

class _PhotoSourceButton extends StatelessWidget {
  const _PhotoSourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
