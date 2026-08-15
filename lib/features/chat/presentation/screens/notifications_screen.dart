import 'package:flutter/material.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/notification.dart';
import 'chat_room_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final AuthUser currentUser;

  const NotificationsScreen({super.key, required this.currentUser});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _chatService = ChatService();
  List<AppNotification> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _loading = true);
    try {
      final list = await _chatService.getNotifications();
      if (mounted) {
        setState(() {
          _notifications = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load notifications: $e')),
        );
      }
    }
  }

  Future<void> _markAllRead() async {
    try {
      await _chatService.markAllNotificationsRead();
      await _fetchNotifications();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark read: $e')),
        );
      }
    }
  }

  Future<void> _handleTap(AppNotification notification) async {
    // Mark as read
    if (!notification.read) {
      try {
        await _chatService.markNotificationRead(notification.id);
      } catch (_) {}
    }

    if ((notification.type == 'CHAT' || notification.type == 'CHAT_ASSIGNMENT' || notification.type == 'CHAT_GROUP_ADD') &&
        notification.chatRoomId != null &&
        mounted) {
      // Show loader
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F))),
      );

      try {
        final room = await _chatService.getGroupInfo(notification.chatRoomId!);
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatRoomScreen(
                chatRoom: room,
                currentUser: widget.currentUser,
                highlightMessageId: notification.messageId,
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to open chat room: $e')),
          );
        }
      }
    } else {
      // Just refresh
      _fetchNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0D8B6F),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: _notifications.isEmpty ? null : _markAllRead,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F)))
          : _notifications.isEmpty
              ? const Center(
                  child: Text(
                    'No notifications yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchNotifications,
                  child: ListView.builder(
                    itemCount: _notifications.length,
                    itemBuilder: (context, index) {
                      final item = _notifications[index];
                      return Container(
                        color: item.read ? Colors.transparent : Colors.green.withValues(alpha: 0.05),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.read ? Colors.grey.shade200 : const Color(0xFFE8F5E9),
                            child: Icon(
                              switch (item.type) {
                                'CHAT' => Icons.chat,
                                'MATH_STRUGGLE' => Icons.calculate_rounded,
                                _ => Icons.notifications,
                              },
                              color: item.read ? Colors.grey : const Color(0xFF0D8B6F),
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: item.read ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(item.body),
                          trailing: Text(
                            '${item.createdAt.hour.toString().padLeft(2, '0')}:${item.createdAt.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          onTap: () => _handleTap(item),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
