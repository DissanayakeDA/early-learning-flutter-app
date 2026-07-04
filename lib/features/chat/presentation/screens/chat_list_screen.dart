import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';

import 'package:early_learning_flutter_app/l10n/app_localizations.dart';

import '../../../auth/data/models/auth_models.dart';
import '../../data/services/chat_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_room.dart';
import 'chat_room_screen.dart';
import 'create_group_screen.dart';
import 'select_contact_screen.dart';
import '../../data/services/quiet_hours_service.dart';
import '../../data/services/translation_service.dart';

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

  // Cache of userId -> isInQuietHours for DM teacher rooms
  final _quietHoursService = QuietHoursService();
  final Map<String, bool> _quietHoursCache = {};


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
              unreadCount: message.senderId != widget.currentUser.id ? _rooms[i].unreadCount + 1 : _rooms[i].unreadCount,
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
    
    try {
      await _chatService.markRoomAsSeen(roomId);
    } catch (e) {
      debugPrint('Failed to mark room as seen on backend: $e');
    }

    setState(() {
      _roomLastReadTimes[roomId] = now;
      for (int i = 0; i < _rooms.length; i++) {
        if (_rooms[i].id == roomId) {
          _rooms[i] = ChatRoom(
            id: _rooms[i].id,
            name: _rooms[i].name,
            description: _rooms[i].description,
            profileImageUrl: _rooms[i].profileImageUrl,
            isGroup: _rooms[i].isGroup,
            isPrivateNote: _rooms[i].isPrivateNote,
            requiresReply: _rooms[i].requiresReply,
            seenAt: _rooms[i].seenAt,
            unreadCount: 0,
            createdAt: _rooms[i].createdAt,
            updatedAt: _rooms[i].updatedAt,
            members: _rooms[i].members,
            messages: _rooms[i].messages,
          );
          break;
        }
      }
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
        // Load quiet hours badges for parent users looking at DM rooms
        if (widget.currentUser.role == 'PARENT') {
          _loadQuietHoursStatuses(rooms);
        }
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

  Future<void> _loadQuietHoursStatuses(List<ChatRoom> rooms) async {
    for (final room in rooms) {
      if (!room.isGroup && !room.isPrivateNote) {
        final otherMember = room.members.where((m) => m.userId != widget.currentUser.id).firstOrNull;
        if (otherMember != null && otherMember.user?.role == 'TEACHER') {
          final isInQH = await _quietHoursService.isTeacherInQuietHours(otherMember.userId);
          if (mounted) {
            setState(() => _quietHoursCache[otherMember.userId] = isInQH);
          }
        }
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
        } else if (latestMessage.messageType == 'VOICE') {
          msgContent = AppLocalizations.of(context)!.chatVoiceMessage;
        } else {
          msgContent = latestMessage.content ?? '';
        }
        
        final prefix = latestMessage.isAutoReply
            ? '🤖 ${AppLocalizations.of(context)!.chatAutoReply} | '
            : latestMessage.isPrivateTargeted
                ? '🔒 ${AppLocalizations.of(context)!.chatPrivateMessage} | '
                : '';
        return '$prefix$senderName: $msgContent';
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
      if (room.profileImageUrl != null && room.profileImageUrl!.isNotEmpty) {
        return CircleAvatar(
          backgroundImage: NetworkImage(room.profileImageUrl!),
        );
      }
      return const CircleAvatar(
        backgroundColor: Color(0xFFE8F5E9),
        child: Icon(Icons.group, color: Color(0xFF0D8B6F)),
      );
    }
    final isParticipant = room.members.any((m) => m.userId == widget.currentUser.id);
    if (isParticipant) {
      final otherMembers = room.members.where((m) => m.userId != widget.currentUser.id).toList();
      final otherUser = otherMembers.isEmpty ? null : otherMembers.first.user;
      final name = otherUser?.chatNickname ?? otherUser?.name ?? 'Me';
      if (otherUser != null && otherUser.profileImageUrl != null && otherUser.profileImageUrl!.isNotEmpty) {
        return CircleAvatar(
          backgroundImage: NetworkImage(otherUser.profileImageUrl!),
        );
      }
      return CircleAvatar(
        backgroundColor: const Color(0xFFE0F2FE),
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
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
    return _getUnreadMessageCount(room) > 0;
  }

  void _showNewChatMenu() {
    final isStaff = widget.currentUser.role == 'INSTITUTE_ADMIN' ||
        widget.currentUser.role == 'TEACHER';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.2),
      isScrollControlled: true,
      builder: (context) {
        Widget buildCard({
          required IconData icon,
          required String title,
          required String subtitle,
          required VoidCallback onTap,
        }) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: const Color(0xFF0D8B6F).withOpacity(0.1),
                width: 1.2,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: const Color(0xFF0D8B6F), size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Color(0xFF18302A),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Color(0xFF5A6F6A),
                                fontSize: 12,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF5A6F6A), size: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF3F6F5),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            border: Border(
              top: BorderSide(
                color: const Color(0xFF0D8B6F).withOpacity(0.15),
                width: 1.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D8B6F).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    AppLocalizations.of(context)!.chatStartChat,
                    style: const TextStyle(
                      color: Color(0xFF18302A),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                buildCard(
                  icon: Icons.message,
                  title: AppLocalizations.of(context)!.chatNewMessageInbox,
                  subtitle: AppLocalizations.of(context)!.chatStartDirectMessageDesc,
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
                if (isStaff)
                  buildCard(
                    icon: Icons.group_add,
                    title: AppLocalizations.of(context)!.chatNewGroupChat,
                    subtitle: AppLocalizations.of(context)!.chatCreateGroupChatDesc,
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
                const SizedBox(height: 24),
              ],
            ),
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
    if (room.isPrivateNote) return 0;
    
    // We can rely on the backend provided unreadCount.
    // If there are real-time messages added to the list that are newer than 
    // the last read time (if any) or just in general, we could calculate it,
    // but the simplest is just using the backend value which we'll update in real-time.
    return room.unreadCount;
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D8B6F).withOpacity(0.04),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D8B6F).withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0D8B6F).withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.forum_rounded,
                        size: 32,
                        color: Color(0xFF0D8B6F),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    right: 18,
                    child: Icon(
                      Icons.star_rounded, 
                      color: const Color(0xFFFF8F00).withOpacity(0.8), 
                      size: 20,
                    ),
                  ),
                  Positioned(
                    bottom: 22,
                    left: 20,
                    child: Icon(
                      Icons.star_rounded, 
                      color: const Color(0xFF0D8B6F).withOpacity(0.5), 
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context)!.chatNoChatsYet,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.chatStartConversationDesc,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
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

          final latestMsg = room.messages.isNotEmpty ? room.messages.first : null;
          final isTargetedPrivate = latestMsg != null &&
              latestMsg.isPrivateTargeted &&
              latestMsg.senderId != widget.currentUser.id;

          final roomWidget = Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: isPrivateNote
                  ? const Color(0xFFF0F9FF)
                  : isTargetedPrivate
                      ? const Color(0xFFFAF5FF) // Light elegant lavender for targeted private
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
                  : isTargetedPrivate
                      ? Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.2), width: 1.5)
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
                          if (isTargetedPrivate)
                            Positioned(
                              bottom: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFA855F7),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.lock, color: Colors.white, size: 10),
                              ),
                            ),
                          // 🌙 Quiet Hours badge for teachers in DM rooms (visible to parents)
                          if (!room.isGroup && !room.isPrivateNote) ...[(() {
                            final otherMember = room.members.where((m) => m.userId != widget.currentUser.id).firstOrNull;
                            final isInQH = otherMember != null && (_quietHoursCache[otherMember.userId] ?? false);
                            if (!isInQH) return const SizedBox.shrink();
                            return Positioned(
                              top: -4,
                              left: -4,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1B4B),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF818CF8).withValues(alpha: 0.6),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text('🌙', style: TextStyle(fontSize: 10)),
                              ),
                            );
                          })()],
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

          if (room.isGroup) {
            return roomWidget;
          }

          return Dismissible(
            key: Key(room.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_forever_rounded, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              return await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(AppLocalizations.of(context)!.chatConfirmDeleteTitle),
                  content: Text(AppLocalizations.of(context)!.chatConfirmDeleteDesc),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(AppLocalizations.of(context)!.chatNo),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(AppLocalizations.of(context)!.chatYes, style: const TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
            onDismissed: (direction) async {
              try {
                await _chatService.deleteRoom(room.id);
                setState(() {
                  _rooms.removeWhere((r) => r.id == room.id);
                });
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('චැට් එක මැකීම අසාර්ථක විය: $e'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              }
            },
            child: roomWidget,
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

  void _showTranslationSettingsSheet() async {
    final prefs = await SharedPreferences.getInstance();
    String currentLang = prefs.getString('chat_preferred_language') ?? 'en';

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF3F6F5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.translate_rounded, color: Color(0xFF0D8B6F), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.chatSettingsTranslation,
                            style: const TextStyle(
                              color: Color(0xFF18302A),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.chatSelectLanguage,
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ...TranslationService.supportedLanguages.entries.map((entry) {
                    final isSelected = currentLang == entry.key;
                    String flag = '🌐';
                    if (entry.key == 'en') flag = '🇺🇸';
                    if (entry.key == 'si' || entry.key == 'ta') flag = '🇱🇰';

                    return Card(
                      elevation: 0,
                      color: isSelected ? Colors.white : Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF0D8B6F) : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? const Color(0xFF0D8B6F).withValues(alpha: 0.1)
                              : Colors.grey.shade200,
                          child: Text(flag, style: const TextStyle(fontSize: 18)),
                        ),
                        title: Text(
                          entry.value,
                          style: TextStyle(
                            color: const Color(0xFF18302A),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0D8B6F))
                            : null,
                        onTap: () async {
                          await prefs.setString('chat_preferred_language', entry.key);
                          setSheetState(() {
                            currentLang = entry.key;
                          });
                          if (mounted) {
                            setState(() {}); // refresh chat list screen to apply new pref
                          }
                          Future.delayed(const Duration(milliseconds: 250), () {
                            if (Navigator.canPop(context)) Navigator.pop(context);
                          });
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showQuietHoursSettingsSheet() async {
    setState(() => _loading = true);
    QuietHoursConfig? qh;
    try {
      qh = await _quietHoursService.getMyQuietHours();
    } catch (e) {
      debugPrint('Failed to load quiet hours: $e');
    }
    setState(() => _loading = false);

    if (qh == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('නිවාඩු කාලය පැටවීම අසාර්ථක විය (Failed to load quiet hours)')),
        );
      }
      return;
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> saveSettings() async {
              try {
                final saved = await _quietHoursService.setMyQuietHours(qh!);
                setSheetState(() {
                  qh = saved;
                });
                if (mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('සුරැකීම අසාර්ථක විය: $e'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              }
            }

            Future<void> pickTime(bool isStart) async {
              final initial = TimeOfDay(
                hour: isStart ? qh!.startHour : qh!.endHour,
                minute: isStart ? qh!.startMinute : qh!.endMinute,
              );
              final picked = await showTimePicker(
                context: context,
                initialTime: initial,
              );
              if (picked != null) {
                setSheetState(() {
                  qh = QuietHoursConfig(
                    isEnabled: qh!.isEnabled,
                    startHour: isStart ? picked.hour : qh!.startHour,
                    startMinute: isStart ? picked.minute : qh!.startMinute,
                    endHour: isStart ? qh!.endHour : picked.hour,
                    endMinute: isStart ? qh!.endMinute : picked.minute,
                    autoReplyMsg: qh!.autoReplyMsg,
                  );
                });
              }
            }

            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF3F6F5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bedtime_rounded, color: Color(0xFF0D8B6F), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.chatQuietHoursTitle,
                            style: const TextStyle(
                              color: Color(0xFF18302A),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.chatQuietHoursSubtitle,
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        AppLocalizations.of(context)!.chatQuietHoursEnable,
                        style: const TextStyle(color: Color(0xFF18302A), fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context)!.chatQuietHoursEnableDesc,
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
                      value: qh!.isEnabled,
                      activeColor: const Color(0xFF0D8B6F),
                      onChanged: (val) {
                        setSheetState(() {
                          qh = QuietHoursConfig(
                            isEnabled: val,
                            startHour: qh!.startHour,
                            startMinute: qh!.startMinute,
                            endHour: qh!.endHour,
                            endMinute: qh!.endMinute,
                            autoReplyMsg: qh!.autoReplyMsg,
                          );
                        });
                      },
                    ),
                  ),
                  if (qh!.isEnabled) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => pickTime(true),
                            child: Card(
                              elevation: 0,
                              color: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Column(
                                  children: [
                                    Text(AppLocalizations.of(context)!.chatQuietHoursStart, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Text(
                                      QuietHoursConfig.formatTime(qh!.startHour, qh!.startMinute),
                                      style: const TextStyle(
                                        color: Color(0xFF18302A),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.grey),
                        Expanded(
                          child: InkWell(
                            onTap: () => pickTime(false),
                            child: Card(
                              elevation: 0,
                              color: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Column(
                                  children: [
                                    Text(AppLocalizations.of(context)!.chatQuietHoursEnd, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Text(
                                      QuietHoursConfig.formatTime(qh!.endHour, qh!.endMinute),
                                      style: const TextStyle(
                                        color: Color(0xFF18302A),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D8B6F),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 0,
                      ),
                      child: Text(AppLocalizations.of(context)!.chatSaveChanges, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _markAllRoomsAsRead() async {
    setState(() => _loading = true);
    for (final room in _rooms) {
      if (_isRoomUnread(room)) {
        await _markRoomAsRead(room.id);
      }
    }
    setState(() => _loading = false);
  }

  void _clearChatCache() {
    final transService = TranslationService();
    transService.clearCache();
  }

  void _deleteAllInboxRoomsConfirm() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.chatConfirmDeleteAllTitle),
        content: Text(AppLocalizations.of(context)!.chatConfirmDeleteAllDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.chatNo),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.chatYesDeleteAll, style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _loading = true);
      try {
        await _chatService.deleteAllInboxRooms();
        setState(() {
          _rooms.removeWhere((r) => !r.isGroup);
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('මකා දැමීම අසාර්ථක විය: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        setState(() => _loading = false);
      }
    }
  }

  void _showNotificationSettingsSheet() async {
    final prefs = await SharedPreferences.getInstance();
    bool soundEnabled = prefs.getBool('chat_sound_notifications') ?? true;
    bool vibeEnabled = prefs.getBool('chat_vibe_notifications') ?? true;

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF3F6F5),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D8B6F).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF0D8B6F), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.chatSettingsNotifications,
                            style: const TextStyle(
                              color: Color(0xFF18302A),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.chatNotificationDesc,
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: SwitchListTile(
                      title: Text(AppLocalizations.of(context)!.chatNotificationSound, style: const TextStyle(color: Color(0xFF18302A))),
                      value: soundEnabled,
                      activeColor: const Color(0xFF0D8B6F),
                      onChanged: (val) async {
                        await prefs.setBool('chat_sound_notifications', val);
                        setSheetState(() => soundEnabled = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: SwitchListTile(
                      title: Text(AppLocalizations.of(context)!.chatNotificationVibe, style: const TextStyle(color: Color(0xFF18302A))),
                      value: vibeEnabled,
                      activeColor: const Color(0xFF0D8B6F),
                      onChanged: (val) async {
                        await prefs.setBool('chat_vibe_notifications', val);
                        setSheetState(() => vibeEnabled = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAmbientBackground({required Widget child}) {
    return Stack(
      children: [
        // Base colorful gradient
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F7F4), // Soft mint green
                  Color(0xFFFEFDF7), // Soft warm cream
                  Color(0xFFF4F7FA), // Soft lavender/blue
                ],
              ),
            ),
          ),
        ),
        // Ambient green glow at top left
        Positioned(
          top: -60,
          left: -60,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: const Color(0xFF0D8B6F).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Ambient orange glow at bottom right
        Positioned(
          bottom: -40,
          right: -40,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F00).withOpacity(0.07),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Ambient blue glow at mid-left
        Positioned(
          top: 250,
          left: -70,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.06),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Ambient pink/purple glow at mid-right
        Positioned(
          top: 150,
          right: -60,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.04),
              shape: BoxShape.circle,
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildPopupMenuItem({
    required IconData icon,
    required String label,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: 240,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDestructive
                  ? const Color(0xFFFFF1F1).withOpacity(0.9)
                  : const Color(0xFFE8F3EF).withOpacity(0.95),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: isDestructive
                    ? Colors.red.withOpacity(0.25)
                    : const Color(0xFF0D8B6F).withOpacity(0.2),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? Colors.red.withOpacity(0.12)
                        : const Color(0xFF0D8B6F).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isDestructive ? Colors.redAccent : const Color(0xFF0D8B6F),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isDestructive ? Colors.redAccent : const Color(0xFF1E293B),
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSettingsMenu(BuildContext context, RenderBox button) {
    final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<String>(
      context: context,
      position: position.shift(const Offset(-190, 52)),
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      items: [
        PopupMenuItem<String>(
          value: 'translation',
          padding: EdgeInsets.zero,
          height: 44,
          child: CascadingMenuItem(
            index: 0,
            child: _buildPopupMenuItem(
              icon: Icons.translate_rounded,
              label: AppLocalizations.of(context)!.chatSettingsTranslation,
            ),
          ),
        ),
        if (_isAdmin)
          PopupMenuItem<String>(
            value: 'quiet_hours',
            padding: EdgeInsets.zero,
            height: 44,
            child: CascadingMenuItem(
              index: 1,
              child: _buildPopupMenuItem(
                icon: Icons.bedtime_rounded,
                label: AppLocalizations.of(context)!.chatSettingsQuietHours,
              ),
            ),
          ),
        PopupMenuItem<String>(
          value: 'mark_all_read',
          padding: EdgeInsets.zero,
          height: 44,
          child: CascadingMenuItem(
            index: _isAdmin ? 2 : 1,
            child: _buildPopupMenuItem(
              icon: Icons.done_all_rounded,
              label: AppLocalizations.of(context)!.chatSettingsMarkAllRead,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'clear_cache',
          padding: EdgeInsets.zero,
          height: 44,
          child: CascadingMenuItem(
            index: _isAdmin ? 3 : 2,
            child: _buildPopupMenuItem(
              icon: Icons.cleaning_services_rounded,
              label: AppLocalizations.of(context)!.chatSettingsClearCache,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'notifications',
          padding: EdgeInsets.zero,
          height: 44,
          child: CascadingMenuItem(
            index: _isAdmin ? 4 : 3,
            child: _buildPopupMenuItem(
              icon: Icons.notifications_active_rounded,
              label: AppLocalizations.of(context)!.chatSettingsNotifications,
            ),
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete_all_inbox',
          padding: EdgeInsets.zero,
          height: 44,
          child: CascadingMenuItem(
            index: _isAdmin ? 5 : 4,
            child: _buildPopupMenuItem(
              icon: Icons.delete_sweep_rounded,
              label: AppLocalizations.of(context)!.chatSettingsDeleteAllInbox,
              isDestructive: true,
            ),
          ),
        ),
      ],
    ).then((value) {
      if (value == null) return;
      if (value == 'translation') {
        _showTranslationSettingsSheet();
      } else if (value == 'quiet_hours') {
        _showQuietHoursSettingsSheet();
      } else if (value == 'mark_all_read') {
        _markAllRoomsAsRead();
      } else if (value == 'clear_cache') {
        _clearChatCache();
      } else if (value == 'notifications') {
        _showNotificationSettingsSheet();
      } else if (value == 'delete_all_inbox') {
        _deleteAllInboxRoomsConfirm();
      }
    });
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
        backgroundColor: const Color(0xFFF3F6F5),
        appBar: AppBar(
          elevation: 0,
          toolbarHeight: 72,
          backgroundColor: const Color(0xFF0D8B6F),
          foregroundColor: Colors.white,
          title: Text(
            AppLocalizations.of(context)!.chatChatsTab,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 26,
              letterSpacing: -0.5,
              color: Colors.white,
            ),
          ),
          actions: [
            Builder(
              builder: (buttonContext) {
                return AnimatedSettingsButton(
                  onTap: () {
                    final RenderBox renderBox = buttonContext.findRenderObject() as RenderBox;
                    _showSettingsMenu(context, renderBox);
                  },
                );
              },
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(68),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: const Color(0xFF0D8B6F),
                unselectedLabelColor: Colors.white.withValues(alpha: 0.8),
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
            : _buildAmbientBackground(
                child: TabBarView(
                  children: [
                    _isAdmin ? _buildAdminInbox(inboxRooms) : _buildChatList(inboxRooms),
                    _buildChatList(groupRooms),
                  ],
                ),
              ),
        floatingActionButton: widget.currentUser.role == 'PARENT'
            ? null
            : GestureDetector(
                onTap: _showNewChatMenu,
                child: SizedBox(
                  width: 56,
                  height: 60,
                  child: Stack(
                    children: [
                      // 3D Depth Layer (translucent darker orange base)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFC76D00).withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      // 3D Face Layer (Glassmorphism + Gradient, No drop shadows)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFFFFB74D).withOpacity(0.85), // Soft bright orange highlight
                                    const Color(0xFFFF8F00).withOpacity(0.6),  // Translucent body orange
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.55), // Bright glass-refraction border
                                  width: 1.5,
                                ),
                              ),
                              child: const Center(
                                child: Icon(Icons.add, color: Colors.white, size: 28),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class AnimatedSettingsButton extends StatefulWidget {
  final VoidCallback onTap;
  const AnimatedSettingsButton({super.key, required this.onTap});

  @override
  State<AnimatedSettingsButton> createState() => _AnimatedSettingsButtonState();
}

class _AnimatedSettingsButtonState extends State<AnimatedSettingsButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: Tween<double>(begin: 0.0, end: 0.25).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      ),
      child: IconButton(
        icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 26),
        onPressed: _handleTap,
      ),
    );
  }
}

class CascadingMenuItem extends StatefulWidget {
  final int index;
  final Widget child;

  const CascadingMenuItem({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<CascadingMenuItem> createState() => _CascadingMenuItemState();
}

class _CascadingMenuItemState extends State<CascadingMenuItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _slideAnimation = Tween<double>(begin: -16.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    Future.delayed(Duration(milliseconds: widget.index * 40), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: widget.child,
          ),
        );
      },
    );
  }
}

