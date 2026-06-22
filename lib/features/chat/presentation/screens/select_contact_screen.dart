import 'package:flutter/material.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import 'chat_room_screen.dart';
import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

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
  List<ChatRoom> _groups = [];
  ChatRoom? _selectedGroupFilter;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  @override
  void dispose() {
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
                  hint: Text(AppLocalizations.of(context)!.chatAllContacts),
                  isExpanded: true,
                  items: [
                    DropdownMenuItem<ChatRoom?>(
                      value: null,
                      child: Text(AppLocalizations.of(context)!.chatAllContacts),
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



  @override
  Widget build(BuildContext context) {
    // Filter contacts based on dropdown selection
    final filteredContacts = _contacts.where((contact) {
      if (_selectedGroupFilter == null) return true;
      return _selectedGroupFilter!.members.any((m) => m.userId == contact.id);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF0F172A),
        title: Text(AppLocalizations.of(context)!.chatSelectContact, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, letterSpacing: -0.5)),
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

                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => _startDirectChat(contact),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: ListTile(
                                      leading: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.blue.withValues(alpha: 0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: CircleAvatar(
                                          backgroundColor: const Color(0xFFE0F2FE),
                                          child: Text(
                                            (contact.chatNickname ?? contact.name)[0].toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.blue,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      title: Text(contact.chatNickname ?? contact.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                      subtitle: Text(contact.role, style: const TextStyle(color: Color(0xFF64748B))),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),

              ],
            ),
    );
  }
}
