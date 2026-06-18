import 'package:flutter/material.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import 'chat_room_screen.dart';
import 'create_group_screen.dart';
import 'select_contact_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key, required this.currentUser});

  final AuthUser currentUser;

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _chatService = ChatService();
  List<ChatRoom> _rooms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  Future<void> _fetchRooms() async {
    setState(() => _loading = true);
    try {
      final rooms = await _chatService.getChatGroups();
      if (mounted) {
        setState(() {
          _rooms = rooms;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading chats: $e')),
        );
      }
    }
  }

  String getRoomDisplayName(ChatRoom room) {
    if (room.isGroup) return room.name;
    final otherMembers = room.members.where((m) => m.userId != widget.currentUser.id).toList();
    if (otherMembers.isEmpty) return 'Me (Saved Messages)';
    if (room.members.any((m) => m.userId == widget.currentUser.id)) {
      // Current user is a participant, show other person's name
      final other = otherMembers.first.user;
      return other?.chatNickname ?? other?.name ?? 'Unknown User';
    } else {
      // Admin/Auditor auditing their teachers' direct messages
      return room.members.map((m) {
        final u = m.user;
        return u?.chatNickname ?? u?.name ?? 'Unknown';
      }).join(' & ');
    }
  }

  String? getRoomSubtitle(ChatRoom room) {
    if (room.isGroup) return room.description;
    if (room.members.any((m) => m.userId == widget.currentUser.id)) {
      final otherMembers = room.members.where((m) => m.userId != widget.currentUser.id).toList();
      if (otherMembers.isNotEmpty) return otherMembers.first.user?.role;
    }
    return 'Direct Message';
  }

  Widget getRoomAvatar(ChatRoom room) {
    if (room.isGroup) {
      return const CircleAvatar(
        backgroundColor: Color(0xFFE8F5E9),
        child: Icon(Icons.group, color: Color(0xFF0D8B6F)),
      );
    }
    final isParticipant = room.members.any((m) => m.userId == widget.currentUser.id);
    if (isParticipant) {
      final otherMembers = room.members.where((m) => m.userId != widget.currentUser.id).toList();
      final name = otherMembers.isEmpty ? 'Me' : (otherMembers.first.user?.name ?? '?');
      return CircleAvatar(
        backgroundColor: const Color(0xFFE0F2FE),
        child: Text(
          name[0].toUpperCase(),
          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      );
    }
    return const CircleAvatar(
      backgroundColor: Color(0xFFFEE2E2),
      child: Icon(Icons.chat_bubble_outline, color: Colors.redAccent),
    );
  }

  void _showNewChatMenu() {
    final isStaff = widget.currentUser.role == 'INSTITUTE_ADMIN' ||
        widget.currentUser.role == 'TEACHER';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Start Chat',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.message, color: Color(0xFF0D8B6F)),
                title: const Text('New Message (Inbox)'),
                subtitle: const Text('Start a direct message with a contact'),
                onTap: () async {
                  Navigator.pop(context);
                  final selected = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SelectContactScreen(currentUser: widget.currentUser),
                    ),
                  );
                  if (selected == true) {
                    _fetchRooms();
                  }
                },
              ),
              if (isStaff) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.group_add, color: Color(0xFF0D8B6F)),
                  title: const Text('New Group Chat'),
                  subtitle: const Text('Create a group chat room'),
                  onTap: () async {
                    Navigator.pop(context);
                    final created = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateGroupScreen(currentUser: widget.currentUser),
                      ),
                    );
                    if (created == true) {
                      _fetchRooms();
                    }
                  },
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatList(List<ChatRoom> rooms) {
    if (rooms.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'No chats available.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchRooms,
      child: ListView.builder(
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return ListTile(
            leading: getRoomAvatar(room),
            title: Text(
              getRoomDisplayName(room),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: getRoomSubtitle(room) != null
                ? Text(
                    getRoomSubtitle(room)!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            onTap: () async {
              final shouldRefresh = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatRoomScreen(
                    chatRoom: room,
                    currentUser: widget.currentUser,
                  ),
                ),
              );
              if (shouldRefresh == true) {
                _fetchRooms();
              }
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inboxRooms = _rooms.where((r) => !r.isGroup).toList();
    final groupRooms = _rooms.where((r) => r.isGroup).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chats', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFF0D8B6F),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3.0,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 16),
            tabs: [
              Tab(text: 'Inbox'),
              Tab(text: 'Groups'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F)))
            : TabBarView(
                children: [
                  _buildChatList(inboxRooms),
                  _buildChatList(groupRooms),
                ],
              ),
        floatingActionButton: widget.currentUser.role == 'PARENT'
            ? null
            : FloatingActionButton(
                backgroundColor: const Color(0xFFFF8F00),
                child: const Icon(Icons.add, color: Colors.white),
                onPressed: _showNewChatMenu,
              ),
      ),
    );
  }
}
