import 'package:flutter/material.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_room.dart';

class GroupInfoScreen extends StatefulWidget {
  const GroupInfoScreen({
    super.key,
    required this.chatRoomId,
    required this.currentUser,
  });

  final String chatRoomId;
  final AuthUser currentUser;

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  final _chatService = ChatService();
  ChatRoom? _chatRoom;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchInfo();
  }

  Future<void> _fetchInfo() async {
    try {
      final room = await _chatService.getGroupInfo(widget.chatRoomId);
      if (mounted) {
        setState(() {
          _chatRoom = room;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load group info: $e')),
        );
      }
    }
  }

  Future<void> _leaveGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content: const Text('Are you sure you want to leave this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _chatService.leaveGroup(widget.chatRoomId);
      if (mounted) {
        // Pop info screen
        Navigator.pop(context);
        // Pop chat room screen to go back to list
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to leave group: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Info'),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _chatRoom == null
              ? const Center(child: Text('Group not found'))
              : Column(
                  children: [
                    const SizedBox(height: 24),
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0xFF0D8B6F),
                      child: Icon(Icons.group, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _chatRoom!.name,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    if (_chatRoom!.description != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _chatRoom!.description!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_chatRoom!.members.length} Members',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _chatRoom!.members.length,
                        itemBuilder: (context, index) {
                          final member = _chatRoom!.members[index];
                          final user = member.user;
                          if (user == null) return const SizedBox.shrink();

                          final isMe = user.id == widget.currentUser.id;
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(user.name[0].toUpperCase()),
                            ),
                            title: Text(isMe ? 'You' : user.name),
                            subtitle: Text(user.role),
                            trailing: member.role == 'ADMIN'
                                ? const Chip(
                                    label: Text('Admin',
                                        style: TextStyle(fontSize: 10)),
                                    backgroundColor: Color(0xFFE8F5E9),
                                  )
                                : null,
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[50],
                            foregroundColor: Colors.red,
                          ),
                          icon: const Icon(Icons.exit_to_app),
                          label: const Text(
                            'Leave Group',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          onPressed: _leaveGroup,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
