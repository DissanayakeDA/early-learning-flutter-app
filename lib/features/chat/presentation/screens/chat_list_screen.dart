import 'package:flutter/material.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';
import 'chat_room_screen.dart';
import 'create_group_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    // Only Manager or Teacher can create groups
    final canCreate = widget.currentUser.role == 'INSTITUTE_ADMIN' ||
        widget.currentUser.role == 'TEACHER';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rooms.isEmpty
              ? const Center(
                  child: Text('No chats available. You will see them here once added to a group.'),
                )
              : RefreshIndicator(
                  onRefresh: _fetchRooms,
                  child: ListView.builder(
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) {
                      final room = _rooms[index];
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE8F5E9),
                          child: Icon(Icons.group, color: Color(0xFF0D8B6F)),
                        ),
                        title: Text(room.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: room.description != null
                            ? Text(room.description!,
                                maxLines: 1, overflow: TextOverflow.ellipsis)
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
                ),
      floatingActionButton: canCreate
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFFF8F00),
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () async {
                final created = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateGroupScreen(),
                  ),
                );
                if (created == true) {
                  _fetchRooms();
                }
              },
            )
          : null,
    );
  }
}
