import 'package:flutter/material.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import 'chat_room_screen.dart';

class SelectContactScreen extends StatefulWidget {
  final AuthUser currentUser;

  const SelectContactScreen({super.key, required this.currentUser});

  @override
  State<SelectContactScreen> createState() => _SelectContactScreenState();
}

class _SelectContactScreenState extends State<SelectContactScreen> {
  final _chatService = ChatService();
  List<AuthUser> _contacts = [];
  bool _loading = true;
  final List<AuthUser> _selectedContacts = [];
  final _messageController = TextEditingController();
  List<ChatRoom> _groups = [];
  ChatRoom? _selectedGroupFilter;
  bool _showBulkTextInput = false;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _chatService.dispose();
    super.dispose();
  }

  Future<void> _fetchContacts() async {
    try {
      final contacts = await _chatService.getChatContacts();
      final rooms = await _chatService.getChatGroups();
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _groups = rooms.where((r) => r.isGroup).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load contacts: $e')),
        );
      }
    }
  }

  Future<void> _startDirectChat(AuthUser contact) async {
    setState(() => _loading = true);
    try {
      final room = await _chatService.createDirectChat(contact.id);
      if (mounted) {
        Navigator.pop(context, true); // Pop select contact screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatRoomScreen(
              chatRoom: room,
              currentUser: widget.currentUser,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start chat: $e')),
        );
      }
    }
  }

  Future<void> _sendBulkMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() => _loading = true);
    try {
      await _chatService.connect();

      for (final contact in _selectedContacts) {
        final room = await _chatService.createDirectChat(contact.id);
        _chatService.sendMessage(
          roomId: room.id,
          content: text,
        );
        await Future.delayed(const Duration(milliseconds: 300));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message sent successfully to all selected contacts.'),
            backgroundColor: Color(0xFF0D8B6F),
          ),
        );
        Navigator.pop(context, true); // Go back and refresh rooms list
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send bulk message: $e')),
        );
      }
    }
  }

  Widget _buildGroupFilter() {
    if (_groups.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFFF3F6F5),
      child: Row(
        children: [
          const Text(
            'Group:',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ChatRoom?>(
                  value: _selectedGroupFilter,
                  hint: const Text('All Contacts'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem<ChatRoom?>(
                      value: null,
                      child: Text('All Contacts'),
                    ),
                    ..._groups.map((group) {
                      return DropdownMenuItem<ChatRoom?>(
                        value: group,
                        child: Text(group.name),
                      );
                    }),
                  ],
                  onChanged: (ChatRoom? value) {
                    setState(() {
                      _selectedGroupFilter = value;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkInputBar() {
    if (_selectedContacts.isEmpty) return const SizedBox.shrink();

    if (_showBulkTextInput) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people_outline, color: Color(0xFF0D8B6F), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Sending to ${_selectedContacts.length} contacts',
                  style: const TextStyle(
                    color: Color(0xFF0D8B6F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showBulkTextInput = false;
                    });
                  },
                  child: const Text('Back', style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Type a message to send to everyone...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE6ECEA)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFF0D8B6F)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F6F5),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: const Color(0xFF0D8B6F),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendBulkMessage,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12,
        ),
        child: Row(
          children: [
            Text(
              '${_selectedContacts.length} contacts selected',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D8B6F),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D8B6F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                setState(() {
                  _showBulkTextInput = true;
                });
              },
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter contacts based on dropdown selection
    final filteredContacts = _contacts.where((contact) {
      if (_selectedGroupFilter == null) return true;
      return _selectedGroupFilter!.members.any((m) => m.userId == contact.id);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Contact', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F)))
          : Column(
              children: [
                _buildGroupFilter(),
                Expanded(
                  child: filteredContacts.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text(
                              'No contacts found matching the selection.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredContacts.length,
                          itemBuilder: (context, index) {
                            final contact = filteredContacts[index];
                            final isSelected = _selectedContacts.any((c) => c.id == contact.id);

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFE0F2FE),
                                child: Text(
                                  (contact.chatNickname ?? contact.name)[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(contact.chatNickname ?? contact.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(contact.role),
                              trailing: Checkbox(
                                value: isSelected,
                                activeColor: const Color(0xFF0D8B6F),
                                onChanged: (bool? checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _selectedContacts.add(contact);
                                    } else {
                                      _selectedContacts.removeWhere((c) => c.id == contact.id);
                                    }
                                  });
                                },
                              ),
                              onTap: () {
                                if (_selectedContacts.isNotEmpty) {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedContacts.removeWhere((c) => c.id == contact.id);
                                    } else {
                                      _selectedContacts.add(contact);
                                    }
                                  });
                                } else {
                                  _startDirectChat(contact);
                                }
                              },
                            );
                          },
                        ),
                ),
                _buildBulkInputBar(),
              ],
            ),
    );
  }
}
