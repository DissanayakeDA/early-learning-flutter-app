import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import '../../models/scheduled_message.dart';
import '../widgets/chat_themes.dart';

class ScheduledMessagesScreen extends StatefulWidget {
  const ScheduledMessagesScreen({
    super.key,
    required this.chatRoom,
    required this.currentUser,
    required this.chatService,
    required this.chatTheme,
  });

  final ChatRoom chatRoom;
  final AuthUser currentUser;
  final ChatService chatService;
  final ChatTheme chatTheme;

  @override
  State<ScheduledMessagesScreen> createState() => _ScheduledMessagesScreenState();
}

class _ScheduledMessagesScreenState extends State<ScheduledMessagesScreen> {
  List<ScheduledMessage> _scheduledMessages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchScheduledMessages();
  }

  Future<void> _fetchScheduledMessages() async {
    setState(() => _isLoading = true);
    try {
      final list = await widget.chatService.getScheduledMessages(widget.chatRoom.id);
      if (mounted) {
        setState(() {
          _scheduledMessages = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${Localizations.localeOf(context).languageCode == 'si' ? 'උපලේඛනගත පණිවිඩ පූරණය කිරීමට අපොහොසත් විය' : Localizations.localeOf(context).languageCode == 'ta' ? 'திட்டமிடப்பட்ட செய்திகளை ஏற்ற முடியவில்லை' : 'Failed to load scheduled messages'}: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteScheduledMessage(String id) async {
    final lang = Localizations.localeOf(context).languageCode;
    final titleText = lang == 'si' ? 'උපලේඛනය අවලංගු කරන්න' : lang == 'ta' ? 'அட்டவணையை ரத்துசெய்' : 'Cancel Schedule';
    final contentText = lang == 'si'
        ? 'මෙම උපලේඛනගත පණිවිඩය අවලංගු කර මකා දැමීමට ඔබට විශ්වාසද?'
        : lang == 'ta'
            ? 'இந்த திட்டமிடப்பட்ட செய்தியை ரத்து செய்து நீக்க வேண்டுமா?'
            : 'Are you sure you want to cancel and delete this scheduled message?';
    final noText = lang == 'si' ? 'නැත' : lang == 'ta' ? 'இல்லை' : 'No';
    final yesText = lang == 'si' ? 'ඔව්, මකන්න' : lang == 'ta' ? 'ஆம், நீக்கு' : 'Yes, Delete';
    final successText = lang == 'si'
        ? 'උපලේඛනගත පණිවිඩය සාර්ථකව මකා දමන ලදී.'
        : lang == 'ta'
            ? 'திட்டமிடப்பட்ட செய்தி வெற்றிகரமாக நீக்கப்பட்டது.'
            : 'Scheduled message deleted successfully.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.chatTheme.backgroundColor,
        title: Text(titleText, style: TextStyle(color: widget.chatTheme.textColor, fontWeight: FontWeight.bold)),
        content: Text(
          contentText,
          style: TextStyle(color: widget.chatTheme.textColor.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(noText, style: TextStyle(color: widget.chatTheme.textColor.withValues(alpha: 0.4))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text(yesText, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.chatService.deleteScheduledMessage(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successText),
            backgroundColor: const Color(0xFF0D8B6F),
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchScheduledMessages();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete scheduled message: $e')),
        );
      }
    }
  }

  void _showScheduleDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ScheduleMessageSheet(
        chatRoomId: widget.chatRoom.id,
        chatService: widget.chatService,
        chatTheme: widget.chatTheme,
        onScheduled: () {
          _fetchScheduledMessages();
        },
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final date = "${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}";
    final hourInt = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return "$date at $hourInt:$min $period";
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
    final barSubtextColor = isPlainWhite ? Colors.black54 : Colors.white38;
    final barIconColor = isPlainWhite ? Colors.black87 : Colors.white70;
    final fabTextColor = isPlainWhite ? Colors.black87 : Colors.white;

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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scheduled Messages',
                              style: TextStyle(fontWeight: FontWeight.bold, color: barTextColor, fontSize: 16),
                            ),
                            Text(
                              widget.chatRoom.name,
                              style: TextStyle(color: barSubtextColor, fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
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
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight + 28),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: widget.chatTheme.quoteAccentColor))
                  : _scheduledMessages.isEmpty
                      ? _buildEmptyState()
                      : _buildList(),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.chatTheme.senderBubbleGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          border: isPlainWhite
              ? Border.all(color: Colors.black.withValues(alpha: 0.12), width: 1.0)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: FloatingActionButton.extended(
          onPressed: _showScheduleDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          icon: Icon(Icons.schedule_rounded, color: fabTextColor),
          label: Text(
            Localizations.localeOf(context).languageCode == 'si'
                ? 'පණිවිඩය උපලේඛනගත කරන්න'
                : Localizations.localeOf(context).languageCode == 'ta'
                    ? 'செய்தியை திட்டமிடுங்கள்'
                    : 'Schedule Message',
            style: TextStyle(color: fabTextColor, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final lang = Localizations.localeOf(context).languageCode;
    final emptyTitle = lang == 'si' ? 'උපලේඛනගත පණිවිඩ නොමැත' : lang == 'ta' ? 'திட்டமிடப்பட்ட செய்திகள் எதுவும் இல்லை' : 'No Scheduled Messages';
    final emptySubtitle = lang == 'si'
        ? 'අනාගතයේදී දෙමාපියන් වෙත ස්වයංක්‍රීයව යැවීම සඳහා යාවත්කාලීන කිරීම්, මතක් කිරීම් හෝ පණිවිඩ උපලේඛනගත කරන්න.'
        : lang == 'ta'
            ? 'எதிர்காலத்தில் பெற்றோருக்கு தானாகவே அனுப்பப்படும் வகையில் புதுப்பிப்புகள், நினைவூட்டல்கள் அல்லது செய்திகளை திட்டமிடுங்கள்.'
            : 'Schedule updates, reminders, or messages to be sent to parents automatically in the future.';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.chatTheme.textColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(color: widget.chatTheme.textColor.withValues(alpha: 0.1)),
            ),
            child: Icon(Icons.schedule_rounded, size: 64, color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            emptyTitle,
            style: TextStyle(color: widget.chatTheme.textColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: widget.chatTheme.textColor.withValues(alpha: 0.5), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final lang = Localizations.localeOf(context).languageCode;
    final sendsPrefix = lang == 'si' ? 'යවන්නේ: ' : lang == 'ta' ? 'அனுப்புகிறது: ' : 'Sends: ';
    final createdPrefix = lang == 'si' ? 'සෑදුවේ: ' : lang == 'ta' ? 'உருவாக்கப்பட்டது: ' : 'Created: ';
    final pendingText = lang == 'si' ? 'වූ පොරොත්තුව' : lang == 'ta' ? 'நிலுவையில் உள்ளது' : 'PENDING';

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: _scheduledMessages.length,
      itemBuilder: (context, index) {
        final msg = _scheduledMessages[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.chatTheme.receiverBubbleColor.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.chatTheme.textColor.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, color: widget.chatTheme.quoteAccentColor, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '$sendsPrefix${_formatDateTime(msg.scheduledFor)}',
                        style: TextStyle(
                          color: widget.chatTheme.quoteAccentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                    onPressed: () => _deleteScheduledMessage(msg.id),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                msg.content ?? '',
                style: TextStyle(color: widget.chatTheme.textColor, fontSize: 15),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$createdPrefix${_formatDateTime(msg.createdAt)}',
                    style: TextStyle(color: widget.chatTheme.textColor.withValues(alpha: 0.5), fontSize: 10),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      pendingText,
                      style: const TextStyle(color: Colors.orangeAccent, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScheduleMessageSheet extends StatefulWidget {
  const _ScheduleMessageSheet({
    required this.chatRoomId,
    required this.chatService,
    required this.onScheduled,
    required this.chatTheme,
  });

  final String chatRoomId;
  final ChatService chatService;
  final VoidCallback onScheduled;
  final ChatTheme chatTheme;

  @override
  State<_ScheduleMessageSheet> createState() => _ScheduleMessageSheetState();
}

class _ScheduleMessageSheetState extends State<_ScheduleMessageSheet> {
  final _controller = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: widget.chatTheme.quoteAccentColor,
            onPrimary: Colors.white,
            surface: widget.chatTheme.backgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: ColorScheme.dark(
            primary: widget.chatTheme.quoteAccentColor,
            onPrimary: Colors.white,
            surface: widget.chatTheme.backgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _schedule() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter message content.')),
      );
      return;
    }

    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time.')),
      );
      return;
    }

    final scheduledDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (scheduledDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scheduled time must be in the future.')),
      );
      return;
    }

    try {
      await widget.chatService.createScheduledMessage(
        chatRoomId: widget.chatRoomId,
        content: content,
        scheduledFor: scheduledDateTime,
      );
      widget.onScheduled();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message scheduled successfully!'),
            backgroundColor: Color(0xFF0D8B6F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final lang = Localizations.localeOf(context).languageCode;
        final failText = lang == 'si' ? 'පණිවිඩය උපලේඛනගත කිරීමට අපොහොසත් විය' : lang == 'ta' ? 'செய்தியைத் திட்டமிட முடியவில்லை' : 'Failed to schedule message';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$failText: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final lang = Localizations.localeOf(context).languageCode;
    final scheduleTitle = lang == 'si' ? 'පණිවිඩයක් උපලේඛනගත කරන්න' : lang == 'ta' ? 'ஒரு செய்தியை திட்டமிடுங்கள்' : 'Schedule a Message';
    final hintText = lang == 'si'
        ? 'පසුව යැවීමට පණිවිඩය ලියන්න...'
        : lang == 'ta'
            ? 'பிறகு அனுப்ப வேண்டிய செய்தியைத் தட்டச்சு செய்யவும்...'
            : 'Type message to send later...';
    final pickDateText = lang == 'si' ? 'දිනය තෝරන්න' : lang == 'ta' ? 'தேதியைத் தேர்ந்தெடுக்கவும்' : 'Pick Date';
    final pickTimeText = lang == 'si' ? 'වේලාව තෝරන්න' : lang == 'ta' ? 'நேரத்தைத் தேர்ந்தெடுக்கவும்' : 'Pick Time';
    final confirmScheduleText = lang == 'si' ? 'තහවුරු කර උපලේඛනගත කරන්න' : lang == 'ta' ? 'உறுதிசெய்து திட்டமிடுங்கள்' : 'Confirm & Schedule';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: widget.chatTheme.backgroundColor.withValues(alpha: 0.75),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1.0,
            ),
          ),
          padding: EdgeInsets.only(
            bottom: bottomInset > 0 ? bottomInset + 16 : 24,
            top: 8,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: widget.chatTheme.textColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                scheduleTitle,
                style: TextStyle(color: widget.chatTheme.textColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: widget.chatTheme.textColor == Colors.black
                      ? Colors.black.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: widget.chatTheme.textColor.withValues(alpha: 0.15)),
                ),
                child: TextField(
                  controller: _controller,
                  style: TextStyle(color: widget.chatTheme.textColor, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(color: widget.chatTheme.textColor.withValues(alpha: 0.4), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: widget.chatTheme.textColor.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: widget.chatTheme.textColor.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, color: widget.chatTheme.quoteAccentColor, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _selectedDate == null
                                    ? pickDateText
                                    : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
                                style: TextStyle(
                                  color: _selectedDate == null
                                      ? widget.chatTheme.textColor.withValues(alpha: 0.4)
                                      : widget.chatTheme.textColor,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: widget.chatTheme.textColor.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: widget.chatTheme.textColor.withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time_rounded, color: widget.chatTheme.quoteAccentColor, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _selectedTime == null
                                    ? pickTimeText
                                    : "${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}",
                                style: TextStyle(
                                  color: _selectedTime == null
                                      ? widget.chatTheme.textColor.withValues(alpha: 0.4)
                                      : widget.chatTheme.textColor,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _schedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.chatTheme.quoteAccentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.schedule_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text(confirmScheduleText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
