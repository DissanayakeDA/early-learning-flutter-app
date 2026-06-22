import 'package:flutter/material.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import '../../models/chat_member.dart';

class BroadcastMessageSheet extends StatefulWidget {
  const BroadcastMessageSheet({
    super.key,
    required this.chatService,
    required this.chatRoom,
    required this.currentUser,
  });

  final ChatService chatService;
  final ChatRoom chatRoom;
  final AuthUser currentUser;

  @override
  State<BroadcastMessageSheet> createState() => _BroadcastMessageSheetState();
}

class _BroadcastMessageSheetState extends State<BroadcastMessageSheet> {
  final _messageController = TextEditingController();
  final Set<String> _selectedUserIds = {};
  
  int _currentStep = 0; // 0: Compose, 1: Select Contacts, 2: Sending/Success
  bool _isSending = false;
  int _sentCount = 0;
  bool _success = false;
  bool _replyRequired = false;

  late List<ChatMember> _eligibleMembers;

  @override
  void initState() {
    super.initState();
    // Exclude current user from the list
    _eligibleMembers = widget.chatRoom.members
        .where((m) => m.userId != widget.currentUser.id && m.user != null)
        .toList();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendPrivateNote() async {
    if (_selectedUserIds.isEmpty) return;
    
    setState(() {
      _currentStep = 2;
      _isSending = true;
      _sentCount = 0;
    });

    final tag = _replyRequired ? "[RR]" : "[RO]";
    final messageContent = "🔒 Private Note $tag from ${widget.chatRoom.name}:\n\n${_messageController.text.trim()}";

    try {
      for (final userId in _selectedUserIds) {
        // Create or get direct chat
        final directRoom = await widget.chatService.createDirectChat(userId);
        
        // Send message
        widget.chatService.sendMessage(
          roomId: directRoom.id,
          content: messageContent,
          messageType: 'TEXT',
        );

        if (mounted) {
          setState(() {
            _sentCount++;
          });
        }
        
        // Small delay to prevent socket flooding
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (mounted) {
        setState(() {
          _isSending = false;
          _success = true;
        });
        
        // Close sheet after short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending private note: $e')),
        );
      }
    }
  }

  void _toggleSelectAll() {
    setState(() {
      if (_selectedUserIds.length == _eligibleMembers.length) {
        _selectedUserIds.clear();
      } else {
        _selectedUserIds.addAll(_eligibleMembers.map((m) => m.userId));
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
          builder: (context, value, child) {
            return Transform.scale(
              scale: Curves.easeOutBack.transform(value),
              child: Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: _buildSendingStep(),
        ),
      );
    }

    // Bottom sheet max height
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B), // Dark blue-gray background
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: bottomInset > 0 ? bottomInset + 16 : 24,
        top: 8,
        left: 20,
        right: 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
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
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Flexible(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation);
                return SlideTransition(
                  position: offsetAnimation,
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: _buildCurrentStep(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildComposeStep();
      case 1:
        return _buildSelectContactsStep();
      case 2:
        return _buildSendingStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildComposeStep() {
    return Column(
      key: const ValueKey(0),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_note_rounded, color: Color(0xFF38BDF8), size: 28),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Private Note',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Send a private note to multiple members',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: TextField(
            controller: _messageController,
            maxLines: 5,
            minLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              hintText: 'Type your message here...',
              hintStyle: TextStyle(color: Colors.white38),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // 3D Toggle for Reply Required / Read Only
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _replyRequired = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: !_replyRequired ? const Color(0xFF1E293B) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: !_replyRequired
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.1),
                                blurRadius: 1,
                                offset: const Offset(0, -1),
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        'Read Only',
                        style: TextStyle(
                          color: !_replyRequired ? Colors.white : Colors.white54,
                          fontWeight: !_replyRequired ? FontWeight.bold : FontWeight.normal,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _replyRequired = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _replyRequired ? const Color(0xFF38BDF8) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _replyRequired
                          ? [
                              BoxShadow(
                                color: const Color(0xFF38BDF8).withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        'Reply Required',
                        style: TextStyle(
                          color: _replyRequired ? Colors.black87 : Colors.white54,
                          fontWeight: _replyRequired ? FontWeight.bold : FontWeight.normal,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            if (_messageController.text.trim().isEmpty) return;
            setState(() {
              _currentStep = 1;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF38BDF8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Next: Select Members',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSelectContactsStep() {
    final allSelected = _selectedUserIds.length == _eligibleMembers.length && _eligibleMembers.isNotEmpty;

    return Column(
      key: const ValueKey(1),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
              onPressed: () => setState(() => _currentStep = 0),
            ),
            const Expanded(
              child: Text(
                'Select Recipients',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _toggleSelectAll,
              icon: Icon(
                allSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                color: const Color(0xFF38BDF8),
                size: 20,
              ),
              label: Text(
                allSelected ? 'Deselect All' : 'Select All',
                style: const TextStyle(color: Color(0xFF38BDF8)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Flexible(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _eligibleMembers.length,
              itemBuilder: (context, index) {
                final member = _eligibleMembers[index];
                final user = member.user!;
                final isSelected = _selectedUserIds.contains(member.userId);
                final displayName = user.chatNickname ?? user.name;
                final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';

                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedUserIds.remove(member.userId);
                      } else {
                        _selectedUserIds.add(member.userId);
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: user.role == 'PARENT' 
                              ? Colors.blue.withValues(alpha: 0.2) 
                              : Colors.orange.withValues(alpha: 0.2),
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: user.role == 'PARENT' ? Colors.blue : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Name & Role
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                user.role == 'PARENT' ? 'Parent / Member' : 'Admin / Teacher',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Custom animated checkbox
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF38BDF8) : Colors.white38,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _selectedUserIds.isEmpty ? null : _sendPrivateNote,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D8B6F), // Premium Green
            disabledBackgroundColor: Colors.grey.withValues(alpha: 0.2),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.send_rounded, size: 20),
              const SizedBox(width: 8),
              Text(
                'Send to ${_selectedUserIds.length} members',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSendingStep() {
    return Container(
      key: const ValueKey(2),
      width: 260,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 2,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_success) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D8B6F), Color(0xFF059669)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D8B6F).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sent Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const CircularProgressIndicator(
                color: Color(0xFF38BDF8),
                strokeWidth: 4,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sending...',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
