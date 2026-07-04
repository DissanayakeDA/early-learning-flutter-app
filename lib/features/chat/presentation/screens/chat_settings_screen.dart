import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/translation_service.dart';
import '../../data/services/quiet_hours_service.dart';
import '../../../auth/data/models/auth_models.dart';
import '../widgets/chat_themes.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

class ChatSettingsScreen extends StatefulWidget {
  const ChatSettingsScreen({
    super.key,
    required this.chatTheme,
    required this.currentUser,
  });

  final ChatTheme chatTheme;
  final AuthUser currentUser;

  @override
  State<ChatSettingsScreen> createState() => _ChatSettingsScreenState();
}

class _ChatSettingsScreenState extends State<ChatSettingsScreen> {
  bool _enterIsSend = false;
  bool _mediaAutoDownload = true;
  bool _readReceipts = true;
  String _preferredLang = 'en';
  bool _loading = true;

  // Quiet Hours state (teachers only)
  final _quietHoursService = QuietHoursService();
  QuietHoursConfig? _quietHours;
  bool _savingQuietHours = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    if (widget.currentUser.role == 'TEACHER') {
      _loadQuietHours();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _enterIsSend = prefs.getBool('chat_enter_is_send') ?? false;
      _mediaAutoDownload = prefs.getBool('chat_media_auto_download') ?? true;
      _readReceipts = prefs.getBool('chat_read_receipts') ?? true;
      _preferredLang = prefs.getString('chat_preferred_language') ?? 'en';
      _loading = false;
    });
  }

  Future<void> _saveBoolSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _savePreferredLang(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chat_preferred_language', lang);
    setState(() => _preferredLang = lang);
  }

  Future<void> _loadQuietHours() async {
    final qh = await _quietHoursService.getMyQuietHours();
    if (mounted) {
      setState(() {
        _quietHours = qh;
      });
    }
  }

  Future<void> _saveQuietHours(QuietHoursConfig config) async {
    setState(() => _savingQuietHours = true);
    try {
      final configWithMsg = QuietHoursConfig(
        isEnabled: config.isEnabled,
        startHour: config.startHour,
        startMinute: config.startMinute,
        endHour: config.endHour,
        endMinute: config.endMinute,
        autoReplyMsg: null,
      );
      final saved = await _quietHoursService.setMyQuietHours(configWithMsg);
      if (mounted) {
        setState(() {
          _quietHours = saved;
          _savingQuietHours = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.chatQuietHoursSaved),
            backgroundColor: widget.chatTheme.appBarColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _savingQuietHours = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.chatQuietHoursFailedSave(e.toString())),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _pickTime({
    required bool isStart,
  }) async {
    final qh = _quietHours!;
    final initial = TimeOfDay(
      hour: isStart ? qh.startHour : qh.endHour,
      minute: isStart ? qh.startMinute : qh.endMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: widget.chatTheme.quoteAccentColor,
            surface: widget.chatTheme.backgroundColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    final updated = QuietHoursConfig(
      isEnabled: qh.isEnabled,
      startHour: isStart ? picked.hour : qh.startHour,
      startMinute: isStart ? picked.minute : qh.startMinute,
      endHour: isStart ? qh.endHour : picked.hour,
      endMinute: isStart ? qh.endMinute : picked.minute,
      autoReplyMsg: qh.autoReplyMsg,
    );
    setState(() => _quietHours = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 24),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Chat Settings',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: DoodleBackground(
        themeId: widget.chatTheme.id,
        child: _loading
            ? Center(child: CircularProgressIndicator(color: widget.chatTheme.quoteAccentColor))
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  16.0,
                  MediaQuery.of(context).padding.top + kToolbarHeight + 28,
                  16.0,
                  16.0,
                ),
                children: [
                  // Settings card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Enter is send', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Enter key will send your message', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          value: _enterIsSend,
                          activeColor: widget.chatTheme.quoteAccentColor,
                          onChanged: (value) {
                            setState(() => _enterIsSend = value);
                            _saveBoolSetting('chat_enter_is_send', value);
                          },
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                        SwitchListTile(
                          title: const Text('Media auto-download', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Automatically download photos and videos', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          value: _mediaAutoDownload,
                          activeColor: widget.chatTheme.quoteAccentColor,
                          onChanged: (value) {
                            setState(() => _mediaAutoDownload = value);
                            _saveBoolSetting('chat_media_auto_download', value);
                          },
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
                        SwitchListTile(
                          title: const Text('Read receipts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Show ticks when messages are read', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          value: _readReceipts,
                          activeColor: widget.chatTheme.quoteAccentColor,
                          onChanged: (value) {
                            setState(() => _readReceipts = value);
                            _saveBoolSetting('chat_read_receipts', value);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Translation section
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: widget.chatTheme.senderBubbleGradient,
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.translate_rounded, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Translation',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Auto-translate chat messages',
                                    style: TextStyle(color: Colors.white54, fontSize: 11),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),

                        // Language dropdown
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Preferred Language',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Messages will be translated to this language',
                                style: TextStyle(color: Colors.white38, fontSize: 11),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.4),
                                    width: 1.5,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _preferredLang,
                                    isExpanded: true,
                                    dropdownColor: widget.chatTheme.backgroundColor,
                                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: widget.chatTheme.quoteAccentColor),
                                    style: const TextStyle(color: Colors.white, fontSize: 15),
                                    items: TranslationService.supportedLanguages.entries.map((entry) {
                                      return DropdownMenuItem<String>(
                                        value: entry.key,
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 28,
                                              height: 28,
                                              decoration: BoxDecoration(
                                                color: _preferredLang == entry.key
                                                    ? widget.chatTheme.quoteAccentColor.withValues(alpha: 0.2)
                                                    : Colors.white.withValues(alpha: 0.05),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  _flagEmoji(entry.key),
                                                  style: const TextStyle(fontSize: 16),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              entry.value,
                                              style: TextStyle(
                                                color: _preferredLang == entry.key
                                                    ? widget.chatTheme.quoteAccentColor
                                                    : Colors.white,
                                                fontWeight: _preferredLang == entry.key
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        _savePreferredLang(value);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ─── Quiet Hours card ─── (teachers only)
                  if (widget.currentUser.role == 'TEACHER') ...[
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF6366F1),
                                        widget.chatTheme.appBarColor,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.bedtime_rounded, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.chatQuietHoursTitle,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.chatQuietHoursSubtitle,
                                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),

                          if (_quietHours == null)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator(color: Colors.white54, strokeWidth: 2)),
                            )
                          else ...[
                            // Enable toggle
                            SwitchListTile(
                              title: Text(AppLocalizations.of(context)!.chatQuietHoursEnable, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              subtitle: Text(AppLocalizations.of(context)!.chatQuietHoursEnableDesc, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              value: _quietHours!.isEnabled,
                              activeColor: const Color(0xFF818CF8),
                              onChanged: (value) {
                                setState(() {
                                  _quietHours = QuietHoursConfig(
                                    isEnabled: value,
                                    startHour: _quietHours!.startHour,
                                    startMinute: _quietHours!.startMinute,
                                    endHour: _quietHours!.endHour,
                                    endMinute: _quietHours!.endMinute,
                                    autoReplyMsg: _quietHours!.autoReplyMsg,
                                  );
                                });
                              },
                            ),

                            if (_quietHours!.isEnabled) ...[
                              Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),

                              // Time range pickers
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    // Start time
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _pickTime(isStart: true),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: const Color(0xFF818CF8).withValues(alpha: 0.4)),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(AppLocalizations.of(context)!.chatQuietHoursStart, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                              const SizedBox(height: 4),
                                              Text(
                                                _quietHours!.startTimeLabel,
                                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                      child: Icon(Icons.arrow_forward_rounded, color: Colors.white38, size: 20),
                                    ),
                                    // End time
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _pickTime(isStart: false),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.4)),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(AppLocalizations.of(context)!.chatQuietHoursEnd, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                                              const SizedBox(height: 4),
                                              Text(
                                                _quietHours!.endTimeLabel,
                                                style: TextStyle(color: widget.chatTheme.quoteAccentColor, fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Auto-reply message TextField
                              const SizedBox.shrink(),
                            ],

                            // Save button
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _savingQuietHours ? null : () => _saveQuietHours(_quietHours!),
                                  icon: _savingQuietHours
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.save_rounded, size: 16),
                                  label: Text(_savingQuietHours
                                      ? AppLocalizations.of(context)!.chatQuietHoursSaving
                                      : AppLocalizations.of(context)!.chatQuietHoursSave),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4F46E5),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  /// Returns a flag-like emoji for a language code.
  String _flagEmoji(String langCode) {
    switch (langCode) {
      case 'en':
        return '🇬🇧';
      case 'si':
        return '🇱🇰';
      case 'ta':
        return '🇮🇳';
      default:
        return '🌐';
    }
  }
}
