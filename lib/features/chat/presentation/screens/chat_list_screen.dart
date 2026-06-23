import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_message.dart';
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
  Set<String> _readMessageIds = {};
  List<String> _pinnedGroupIds = [];
  int _adminInboxTabIndex = 0; // 0: Received, 1: Sent
  StreamSubscription? _realtimeMessageSub;

  // Per-room last-read timestamps for proper unread tracking
  Map<String, DateTime> _roomLastReadTimes = {};

  bool get _isAdmin => widget.currentUser.role == 'TEACHER' || widget.currentUser.role == 'INSTITUTE_ADMIN';


  @override
  void initState() {
    super.initState();
    _loadReadMessageIds();
    _fetchRooms();
    _initRealtimeListener();
  }

  @override
  void dispose() {
    _realtimeMessageSub?.cancel();
    super.dispose();
  }

  void _initRealtimeListener() {
    _chatService.connect();

    _realtimeMessageSub = _chatService.onMessageReceived.listen((message) {
      if (!mounted) return;
      
      bool roomFound = false;
      setState(() {
        for (int i = 0; i < _rooms.length; i++) {
          if (_rooms[i].id == message.chatRoomId) {
            roomFound = true;
            final updatedMessages = List<ChatMessage>.from(_rooms[i].messages);
            updatedMessages.removeWhere((m) => m.id == message.id);
            updatedMessages.insert(0, message);
            
            _rooms[i] = ChatRoom(
              id: _rooms[i].id,
              name: _rooms[i].name,
              description: _rooms[i].description,
              profileImageUrl: _rooms[i].profileImageUrl,
              isGroup: _rooms[i].isGroup,
              isPrivateNote: _rooms[i].isPrivateNote,
              requiresReply: _rooms[i].requiresReply,
              seenAt: _rooms[i].seenAt,
              createdAt: _rooms[i].createdAt,
              updatedAt: message.createdAt,
              members: _rooms[i].members,
              messages: updatedMessages,
            );
            break;
          }
        }
      });

      if (!roomFound) {
        _fetchRooms();
      }
    });
  }

  Future<void> _loadReadMessageIds() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('room_last_read_'));
    final Map<String, DateTime> readTimes = {};
    for (final key in keys) {
      final roomId = key.replaceFirst('room_last_read_', '');
      final ms = prefs.getInt(key);
      if (ms != null) {
        readTimes[roomId] = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    }
    setState(() {
      _readMessageIds = (prefs.getStringList('read_private_notes') ?? []).toSet();
      _pinnedGroupIds = prefs.getStringList('pinned_groups') ?? [];
      _roomLastReadTimes = readTimes;
    });
  }

  Future<void> _markRoomAsRead(String roomId) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    await prefs.setInt('room_last_read_$roomId', now.millisecondsSinceEpoch);
    setState(() {
      _roomLastReadTimes[roomId] = now;
    });
  }

  Future<void> _toggleGroupPin(String groupId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_pinnedGroupIds.contains(groupId)) {
        _pinnedGroupIds.remove(groupId);
      } else {
        if (_pinnedGroupIds.length >= 3) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.chatPinLimitMsg)),
          );
          return;
        }
        _pinnedGroupIds.add(groupId);
      }
    });
    await prefs.setStringList('pinned_groups', _pinnedGroupIds);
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
    if (room.isGroup) {
      if (room.messages.isNotEmpty) {
        final latestMessage = room.messages.first;
        final sender = latestMessage.sender;
        final isMe = latestMessage.senderId == widget.currentUser.id;
        final senderName = isMe ? 'You' : (sender?.chatNickname ?? sender?.name ?? 'Unknown');
        
        String msgContent = '';
        if (latestMessage.messageType == 'IMAGE') {
          msgContent = '📷 Photo';
        } else if (latestMessage.messageType == 'VIDEO') {
          msgContent = '🎥 Video';
        } else if (latestMessage.messageType == 'DOCUMENT') {
          msgContent = '📄 Document';
        } else {
          msgContent = latestMessage.content ?? '';
        }
        
        return '$senderName: $msgContent';
      }
      return room.description ?? 'No messages yet';
    }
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

  String _getPrivateNoteSubtitle(String content) {
    if (content.contains(':\n\n')) {
      return content.split(':\n\n').first;
    }
    return content.replaceAll('\n', ' ').replaceAll('[RR] ', '').replaceAll('[RO] ', '');
  }

  /// Check if a room is unread based on per-room last-read timestamp
  bool _isRoomUnread(ChatRoom room) {
    if (room.messages.isEmpty) return false;
    final latestMessage = room.messages.first;
    // Own messages don't count as unread
    if (latestMessage.senderId == widget.currentUser.id) return false;

    // Check per-room last-read timestamp
    final lastRead = _roomLastReadTimes[room.id];
    if (lastRead == null) {
      // Never read this room - it's unread if there's a message from someone else
      return true;
    }
    // If the latest message was created after we last read, it's unread
    return latestMessage.createdAt.millisecondsSinceEpoch > lastRead.millisecondsSinceEpoch;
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

  Widget _buildAdminInbox(List<ChatRoom> inboxRooms) {
    final sentRooms = inboxRooms.where((r) => r.members.any((m) => m.userId == widget.currentUser.id && m.role == 'ADMIN')).toList();
    final receivedRooms = inboxRooms.where((r) => !r.members.any((m) => m.userId == widget.currentUser.id && m.role == 'ADMIN')).toList();

    final int unreadReceived = receivedRooms.where(_isRoomUnread).length;
    final int unreadSent = sentRooms.where(_isRoomUnread).length;

    final displayRooms = _adminInboxTabIndex == 0 ? receivedRooms : sentRooms;

    return Column(
      children: [
        _build3DToggle(unreadReceived, unreadSent),
        Expanded(child: _buildChatList(displayRooms)),
      ],
    );
  }

  Widget _build3DToggle(int unreadReceived, int unreadSent) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            alignment: _adminInboxTabIndex == 0 ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.3),
                      blurRadius: 2,
                      offset: const Offset(0, -1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _adminInboxTabIndex = 0),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.chatReceived,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _adminInboxTabIndex == 0 ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                        if (unreadReceived > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadReceived.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _adminInboxTabIndex = 1),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.chatSent,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _adminInboxTabIndex == 1 ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                        if (unreadSent > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadSent.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getUnreadMessageCount(ChatRoom room) {
    if (room.messages.isEmpty) return 0;
    if (room.isPrivateNote) return 0;

    final lastRead = _roomLastReadTimes[room.id];
    if (lastRead == null) {
      return room.messages.where((m) => m.senderId != widget.currentUser.id).length;
    }
    
    return room.messages
        .where((m) => m.senderId != widget.currentUser.id && m.createdAt.isAfter(lastRead))
        .length;
  }

  Widget _buildGlassmorphicUnreadCount(int count) {
    if (count <= 0) return const SizedBox.shrink();
    
    return Container(
      constraints: const BoxConstraints(
        minWidth: 24,
        minHeight: 24,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0D8B6F).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF0D8B6F).withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D8B6F).withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          count.toString(),
          style: const TextStyle(
            color: Color(0xFF096C56),
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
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
      onRefresh: () async {
        await _loadReadMessageIds();
        await _fetchRooms();
      },
      child: ListView.builder(
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          final isPrivateNote = room.isPrivateNote;
          final isReplyRequired = room.requiresReply;
          final bool isUnread = _isRoomUnread(room);
                
          final int priority = _getRoomPriority(room);
          final bool isPinned = priority > 0;

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: isPrivateNote 
                  ? const Color(0xFFF0F9FF) 
                  : (isUnread ? const Color(0xFFF0FDF4) : Colors.white),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              border: isPrivateNote
                  ? Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.08), width: 1.0)
                  : isUnread
                      ? Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.08), width: 1.0)
                      : Border.all(color: Colors.transparent, width: 1.0),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  // Mark room as read immediately when tapping
                  await _markRoomAsRead(room.id);
                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(
                        chatRoom: room,
                        currentUser: widget.currentUser,
                      ),
                    ),
                  ).then((_) async {
                    // Mark as read again when coming back (in case new messages arrived while inside)
                    await _markRoomAsRead(room.id);
                    await _loadReadMessageIds();
                    await _fetchRooms();
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: isPrivateNote 
                                ? CircleAvatar(
                                    radius: 28,
                                    backgroundColor: const Color(0xFF0284C7).withValues(alpha: 0.1),
                                    child: const Icon(Icons.lock_person_rounded, color: Color(0xFF0284C7), size: 28),
                                  )
                                : getRoomAvatar(room),
                          ),
                          if (isPinned)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.push_pin_rounded, color: Colors.white, size: 12),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    getRoomDisplayName(room),
                                    style: TextStyle(
                                      fontWeight: isUnread ? FontWeight.w900 : FontWeight.bold,
                                      fontSize: 16,
                                      color: const Color(0xFF1E293B),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isReplyRequired)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                                    ),
                                    child: const Text(
                                      'Reply Required',
                                      style: TextStyle(fontSize: 10, color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
                                    ),
                                  )
                                else if (isPrivateNote)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.3)),
                                    ),
                                    child: const Text(
                                      'Read Only',
                                      style: TextStyle(fontSize: 10, color: Color(0xFF0284C7), fontWeight: FontWeight.bold),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            isPrivateNote
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          room.messages.isNotEmpty 
                                              ? _getPrivateNoteSubtitle(room.messages.first.content!)
                                              : AppLocalizations.of(context)!.chatNewPrivateNote,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Color(0xFF0284C7), fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                      if (!room.requiresReply && room.seenAt != null && room.members.any((m) => m.userId == widget.currentUser.id && m.role == 'ADMIN'))
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.done_all, size: 12, color: Colors.green),
                                              const SizedBox(width: 4),
                                              Text(
                                                AppLocalizations.of(context)!.chatSeen,
                                                style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  )
                                : getRoomSubtitle(room) != null
                                    ? Text(
                                        getRoomSubtitle(room)!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isUnread ? const Color(0xFF1E293B) : const Color(0xFF64748B),
                                          fontSize: 13,
                                          fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                          ],
                        ),
                      ),
                      if (!room.isPrivateNote) ...[
                        const SizedBox(width: 12),
                        _buildGlassmorphicUnreadCount(_getUnreadMessageCount(room)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  int _getRoomPriority(ChatRoom room) {
    if (room.isGroup) {
      if (_isRoomUnread(room)) return 2; // Unread groups get higher priority
      return _pinnedGroupIds.contains(room.id) ? 1 : 0;
    }
    
    if (room.isPrivateNote) {
      if (room.requiresReply) return 2; // Needs reply
      if (room.seenAt == null) return 1; // Unread Read-Only Note
    }

    if (_isRoomUnread(room)) return 1;

    return 0; // Normal or resolved
  }

  @override
  Widget build(BuildContext context) {
    final inboxRooms = _rooms.where((r) => !r.isGroup).toList();
    
    // Sort inbox rooms by priority then by updatedAt
    inboxRooms.sort((a, b) {
      int priorityA = _getRoomPriority(a);
      int priorityB = _getRoomPriority(b);
      if (priorityA != priorityB) {
        return priorityB.compareTo(priorityA); // Highest priority first
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });

    final groupRooms = _rooms.where((r) => r.isGroup).toList();
    groupRooms.sort((a, b) {
      int priorityA = _getRoomPriority(a);
      int priorityB = _getRoomPriority(b);
      if (priorityA != priorityB) {
        return priorityB.compareTo(priorityA);
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });

    final int unreadInboxCount = inboxRooms.where(_isRoomUnread).length;
    final int unreadGroupsCount = groupRooms.where(_isRoomUnread).length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          elevation: 0,
          toolbarHeight: 70,
          backgroundColor: const Color(0xFFF8FAFC),
          foregroundColor: const Color(0xFF0F172A),
          title: Text(
            AppLocalizations.of(context)!.chatChatsTab,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 28,
              letterSpacing: -0.5,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: const Color(0xFF0D8B6F),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D8B6F).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF64748B),
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.chatInbox),
                        if (unreadInboxCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadInboxCount.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.chatGroupsTab),
                        if (unreadGroupsCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadGroupsCount.toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          )
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF0D8B6F)))
            : TabBarView(
                children: [
                  _isAdmin ? _buildAdminInbox(inboxRooms) : _buildChatList(inboxRooms),
                  _buildChatList(groupRooms),
                ],
              ),
        floatingActionButton: widget.currentUser.role == 'PARENT'
            ? null
            : Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF8F00).withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: FloatingActionButton(
                  backgroundColor: const Color(0xFFFF8F00),
                  elevation: 0,
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                  onPressed: _showNewChatMenu,
                ),
              ),
      ),
    );
  }
}
