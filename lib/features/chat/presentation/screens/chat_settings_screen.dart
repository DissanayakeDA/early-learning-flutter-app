import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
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
      _loading = false;
    });
  }

  Future<void> _saveBoolSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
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
    final isPlainWhite = widget.chatTheme.id == 'plain_white';
    final barBgColor = isPlainWhite
        ? Colors.white.withValues(alpha: 0.9)
        : Colors.black.withValues(alpha: 0.35);
    final barBorderColor = isPlainWhite
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.15);
    final barTextColor = isPlainWhite ? Colors.black87 : Colors.white;
    final barIconColor = isPlainWhite ? Colors.black87 : Colors.white70;

    final cardBgColor = isPlainWhite
        ? Colors.white.withValues(alpha: 0.8)
        : Colors.black.withValues(alpha: 0.35);
    final cardBorderColor = isPlainWhite
        ? Colors.black.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.1);
    final textColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subtextColor = isPlainWhite ? Colors.black54 : Colors.white54;
    final selectItemSubtextColor = isPlainWhite ? Colors.black54 : Colors.white70;
    final hintTextColor = isPlainWhite ? Colors.black38 : Colors.white38;
    final cardDividerColor = isPlainWhite ? Colors.black.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.08);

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
                    color: barBgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: barBorderColor,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new_rounded, color: barIconColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Chat Settings',
                          style: TextStyle(fontWeight: FontWeight.bold, color: barTextColor, fontSize: 16),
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
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: cardBorderColor,
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text('Enter is send', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                          subtitle: Text('Enter key will send your message', style: TextStyle(color: subtextColor, fontSize: 12)),
                          value: _enterIsSend,
                          activeColor: widget.chatTheme.quoteAccentColor,
                          onChanged: (value) {
                            setState(() => _enterIsSend = value);
                            _saveBoolSetting('chat_enter_is_send', value);
                          },
                        ),
                        Divider(color: cardDividerColor, height: 1),
                        SwitchListTile(
                          title: Text('Media auto-download', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                          subtitle: Text('Automatically download photos and videos', style: TextStyle(color: subtextColor, fontSize: 12)),
                          value: _mediaAutoDownload,
                          activeColor: widget.chatTheme.quoteAccentColor,
                          onChanged: (value) {
                            setState(() => _mediaAutoDownload = value);
                            _saveBoolSetting('chat_media_auto_download', value);
                          },
                        ),
                        Divider(color: cardDividerColor, height: 1),
                        SwitchListTile(
                          title: Text('Read receipts', style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                          subtitle: Text('Show ticks when messages are read', style: TextStyle(color: subtextColor, fontSize: 12)),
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



                  // ─── Quiet Hours card ─── (teachers only)
                  if (widget.currentUser.role == 'TEACHER') ...[
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: cardBorderColor,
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
                                  child: Icon(Icons.bedtime_rounded, color: isPlainWhite ? Colors.black87 : Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.chatQuietHoursTitle,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.chatQuietHoursSubtitle,
                                      style: TextStyle(color: subtextColor, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Divider(color: cardDividerColor, height: 1),

                          if (_quietHours == null)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator(color: subtextColor, strokeWidth: 2)),
                            )
                          else ...[
                            // Enable toggle
                            SwitchListTile(
                              title: Text(AppLocalizations.of(context)!.chatQuietHoursEnable, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
                              subtitle: Text(AppLocalizations.of(context)!.chatQuietHoursEnableDesc, style: TextStyle(color: subtextColor, fontSize: 12)),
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
                              Divider(color: cardDividerColor, height: 1),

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
                                            color: isPlainWhite ? Colors.black.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: const Color(0xFF818CF8).withValues(alpha: 0.4)),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(AppLocalizations.of(context)!.chatQuietHoursStart, style: TextStyle(color: selectItemSubtextColor, fontSize: 11)),
                                              const SizedBox(height: 4),
                                              Text(
                                                _quietHours!.startTimeLabel,
                                                style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Icon(Icons.arrow_forward_rounded, color: hintTextColor, size: 20),
                                    ),
                                    // End time
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _pickTime(isStart: false),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isPlainWhite ? Colors.black.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.4)),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(AppLocalizations.of(context)!.chatQuietHoursEnd, style: TextStyle(color: selectItemSubtextColor, fontSize: 11)),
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


}
