import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import '../../models/chat_member.dart';
import 'chat_themes.dart';

class BroadcastMessageSheet extends StatefulWidget {
  const BroadcastMessageSheet({
    super.key,
    required this.chatService,
    required this.chatRoom,
    required this.currentUser,
    required this.chatTheme,
  });

  final ChatService chatService;
  final ChatRoom chatRoom;
  final AuthUser currentUser;
  final ChatTheme chatTheme;

  @override
  State<BroadcastMessageSheet> createState() => _BroadcastMessageSheetState();
}

class _BroadcastMessageSheetState extends State<BroadcastMessageSheet>
    with TickerProviderStateMixin {
  final _messageController = TextEditingController();

  // Per-member reply setting: true = reply required, false = read only
  // If userId is NOT in this map, member is not selected
  final Map<String, bool> _memberReplySettings = {};

  int _currentStep = 0; // 0: Compose, 1: Select & Configure, 2: Sending
  bool _isSending = false;
  int _sentCount = 0;

  late List<ChatMember> _eligibleMembers;

  @override
  void initState() {
    super.initState();
    _eligibleMembers = widget.chatRoom.members
        .where((m) => m.userId != widget.currentUser.id && m.user != null)
        .toList();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  int get _selectedCount => _memberReplySettings.length;

  Future<void> _sendPrivateNotes() async {
    if (_memberReplySettings.isEmpty) return;

    setState(() {
      _currentStep = 2;
      _isSending = true;
      _sentCount = 0;
    });

    final messageContent =
        "🔒 Private Note from ${widget.chatRoom.name}:\n\n${_messageController.text.trim()}";

    try {
      for (final entry in _memberReplySettings.entries) {
        final userId = entry.key;
        final replyRequired = entry.value;

        final privateRoom =
            await widget.chatService.createPrivateNoteChat(userId, replyRequired);

        widget.chatService.sendMessage(
          roomId: privateRoom.id,
          content: messageContent,
          messageType: 'TEXT',
        );

        if (mounted) setState(() => _sentCount++);
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _toggleMember(String userId) {
    setState(() {
      if (_memberReplySettings.containsKey(userId)) {
        _memberReplySettings.remove(userId);
      } else {
        _memberReplySettings[userId] = false; // Default: Read Only
      }
    });
  }

  void _toggleReplyRequired(String userId) {
    if (!_memberReplySettings.containsKey(userId)) return;
    setState(() {
      _memberReplySettings[userId] = !_memberReplySettings[userId]!;
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_memberReplySettings.length == _eligibleMembers.length) {
        _memberReplySettings.clear();
      } else {
        for (final m in _eligibleMembers) {
          _memberReplySettings.putIfAbsent(m.userId, () => false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentStep == 2) {
      return Container(
        height: MediaQuery.of(context).size.height,
        color: Colors.transparent,
        alignment: Alignment.center,
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 400),
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) => Transform.scale(
            scale: Curves.easeOutBack.transform(value),
            child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
          ),
          child: _buildSendingStep(),
        ),
      );
    }

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: widget.chatTheme.backgroundColor.withValues(alpha: 0.75),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: widget.chatTheme.textColor.withValues(alpha: 0.15),
              width: 1.0,
            ),
          ),
          padding: EdgeInsets.only(
            bottom: bottomInset > 0 ? bottomInset + 16 : 24,
            top: 8,
            left: 20,
            right: 20,
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: widget.chatTheme.textColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Flexible(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    final dir = _currentStep == 1 ? 1.0 : -1.0;
                    final offsetAnim = Tween<Offset>(
                      begin: Offset(dir, 0.0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                        parent: animation, curve: Curves.easeOutCubic));
                    return SlideTransition(
                      position: offsetAnim,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: _currentStep == 0 ? _buildComposeStep() : _buildSelectStep(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Step 0: Compose ──────────────────────────────────────────────────────
  Widget _buildComposeStep() {
    final isPlainWhite = widget.chatTheme.id == 'plain_white';
    final textColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subtextColor = isPlainWhite ? Colors.black54 : Colors.white60;
    final hintColor = isPlainWhite ? Colors.black38 : Colors.white38;
    final fieldBg = isPlainWhite ? Colors.black.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.25);
    final fieldBorder = isPlainWhite ? Colors.black.withValues(alpha: 0.08) : Colors.white12;

    return Column(
      key: const ValueKey(0),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_person_rounded,
                  color: widget.chatTheme.quoteAccentColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Private Note',
                    style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Send a private note to selected members',
                    style: TextStyle(color: subtextColor, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Message field
        Container(
          decoration: BoxDecoration(
            color: fieldBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: fieldBorder),
          ),
          child: TextField(
            controller: _messageController,
            maxLines: 5,
            minLines: 3,
            style: TextStyle(color: textColor, fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Type your message here...',
              hintStyle: TextStyle(color: hintColor),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Info chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.tune_rounded, color: widget.chatTheme.quoteAccentColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Next, choose each member and set per-person whether they need to reply or just read.',
                  style: TextStyle(color: subtextColor, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            if (_messageController.text.trim().isEmpty) return;
            setState(() => _currentStep = 1);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.chatTheme.quoteAccentColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Next: Select Members',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Step 1: Select & Configure ───────────────────────────────────────────
  Widget _buildSelectStep() {
    final allSelected = _memberReplySettings.length == _eligibleMembers.length &&
        _eligibleMembers.isNotEmpty;
    final replyCount = _memberReplySettings.values.where((v) => v).length;
    final readCount = _memberReplySettings.values.where((v) => !v).length;

    final isPlainWhite = widget.chatTheme.id == 'plain_white';
    final textColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subtextColor = isPlainWhite ? Colors.black54 : Colors.white60;
    final hintColor = isPlainWhite ? Colors.black38 : Colors.white38;
    final listBg = isPlainWhite ? Colors.black.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.25);
    final listBorder = isPlainWhite ? Colors.black.withValues(alpha: 0.08) : Colors.white12;
    final dividerColor = isPlainWhite ? Colors.black.withValues(alpha: 0.06) : Colors.white10;

    return Column(
      key: const ValueKey(1),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header row
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: subtextColor, size: 20),
              onPressed: () => setState(() => _currentStep = 0),
            ),
            Expanded(
              child: Text(
                'Select Recipients',
                style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              onPressed: _toggleSelectAll,
              icon: Icon(
                allSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: widget.chatTheme.quoteAccentColor,
                size: 20,
              ),
              label: Text(
                allSelected ? 'Deselect All' : 'Select All',
                style: TextStyle(color: widget.chatTheme.quoteAccentColor),
              ),
            ),
          ],
        ),
        // Legend
        Padding(
          padding: const EdgeInsets.only(left: 14, bottom: 10),
          child: Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 13, color: hintColor),
              const SizedBox(width: 4),
              Text('Tap to select  •  ',
                  style: TextStyle(color: hintColor, fontSize: 11)),
              _buildLegendDot(Colors.blueGrey, 'Read'),
              const SizedBox(width: 10),
              _buildLegendDot(widget.chatTheme.quoteAccentColor, 'Reply'),
              Text('  = tap badge to toggle',
                  style: TextStyle(color: hintColor, fontSize: 11)),
            ],
          ),
        ),
        // Member list
        Flexible(
          child: Container(
            decoration: BoxDecoration(
              color: listBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: listBorder),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _eligibleMembers.length,
              separatorBuilder: (_, __) => Divider(
                  height: 1, color: dividerColor, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final member = _eligibleMembers[index];
                final user = member.user!;
                final isSelected = _memberReplySettings.containsKey(member.userId);
                final replyRequired = _memberReplySettings[member.userId] ?? false;
                final displayName = user.chatNickname ?? user.name;
                final initial =
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
                final isParent = user.role == 'PARENT';

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  color: isSelected
                      ? (replyRequired
                          ? widget.chatTheme.quoteAccentColor.withValues(alpha: 0.07)
                          : Colors.blueGrey.withValues(alpha: 0.07))
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () => _toggleMember(member.userId),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          // Circle checkbox
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? (replyRequired
                                      ? widget.chatTheme.quoteAccentColor
                                      : Colors.blueGrey)
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? (replyRequired
                                        ? widget.chatTheme.quoteAccentColor
                                        : Colors.blueGrey)
                                    : (isPlainWhite ? Colors.black38 : Colors.white38),
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check,
                                    size: 16, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          // Avatar
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: isParent
                                ? Colors.blue.withValues(alpha: 0.2)
                                : Colors.orange.withValues(alpha: 0.2),
                            child: Text(
                              initial,
                              style: TextStyle(
                                color: isParent ? Colors.blue : Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Name & role
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: TextStyle(
                                    color: isSelected
                                        ? textColor
                                        : subtextColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  isParent
                                      ? 'Parent / Member'
                                      : 'Admin / Teacher',
                                  style: TextStyle(
                                      color: hintColor, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          // Per-member toggle badge (only when selected)
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => _toggleReplyRequired(member.userId),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: replyRequired
                                      ? LinearGradient(
                                          colors: widget.chatTheme.senderBubbleGradient,
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  color: replyRequired
                                      ? null
                                      : Colors.blueGrey.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: replyRequired
                                        ? widget.chatTheme.quoteAccentColor
                                        : Colors.blueGrey,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      replyRequired
                                          ? Icons.reply_rounded
                                          : Icons.visibility_rounded,
                                      size: 13,
                                      color: replyRequired && isPlainWhite ? Colors.black87 : Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      replyRequired ? 'Reply' : 'Read',
                                      style: TextStyle(
                                          color: replyRequired && isPlainWhite ? Colors.black87 : Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Summary chips
        if (_selectedCount > 0) ...[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (readCount > 0)
                _buildSummaryChip(Icons.visibility_rounded, '$readCount Read Only',
                    Colors.blueGrey.shade300,
                    Colors.blueGrey.withValues(alpha: 0.15)),
              if (replyCount > 0)
                _buildSummaryChip(Icons.reply_rounded, '$replyCount Reply Required',
                    widget.chatTheme.quoteAccentColor,
                    widget.chatTheme.quoteAccentColor.withValues(alpha: 0.12)),
            ],
          ),
          const SizedBox(height: 10),
        ],
        // Send button
        ElevatedButton(
          onPressed: _selectedCount == 0 ? null : _sendPrivateNotes,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D8B6F),
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.12),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.35),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.send_rounded, size: 20),
              const SizedBox(width: 8),
              Text(
                _selectedCount == 0
                    ? 'Select members first'
                    : 'Send to $_selectedCount member${_selectedCount > 1 ? "s" : ""}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Step 2: Sending ──────────────────────────────────────────────────────
  Widget _buildSendingStep() {
    final isPlainWhite = widget.chatTheme.id == 'plain_white';
    final textColor = isPlainWhite ? Colors.black87 : Colors.white;
    final subtextColor = isPlainWhite ? Colors.black54 : Colors.white54;
    final boxBorder = isPlainWhite ? Border.all(color: Colors.black.withValues(alpha: 0.08)) : null;
    final shadowColor = isPlainWhite ? Colors.black.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.4);

    return Container(
      key: const ValueKey(2),
      width: 260,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: widget.chatTheme.backgroundColor,
        borderRadius: BorderRadius.circular(32),
        border: boxBorder,
        boxShadow: [
          BoxShadow(
              color: shadowColor,
              blurRadius: 30,
              offset: const Offset(0, 15)),
          if (!isPlainWhite)
            BoxShadow(
                color: Colors.white.withValues(alpha: 0.1),
                blurRadius: 2,
                offset: const Offset(0, -1)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: widget.chatTheme.quoteAccentColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CircularProgressIndicator(
              color: widget.chatTheme.quoteAccentColor,
              strokeWidth: 4,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Sending $_sentCount / ${_memberReplySettings.length}',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Please wait...',
              style: TextStyle(color: subtextColor, fontSize: 14)),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  Widget _buildSummaryChip(
      IconData icon, String label, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 3),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
