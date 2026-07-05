import 'dart:convert';
import '../../auth/data/models/auth_models.dart';

class PollVote {
  const PollVote({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.option,
    required this.createdAt,
    this.user,
  });

  final String id;
  final String messageId;
  final String userId;
  final String option;
  final DateTime createdAt;
  final AuthUser? user;

  factory PollVote.fromJson(Map<String, dynamic> json) {
    return PollVote(
      id: json['id'] as String,
      messageId: json['messageId'] as String,
      userId: json['userId'] as String,
      option: json['option'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: json['user'] != null
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MessageReaction {
  const MessageReaction({
    required this.userId,
    required this.emoji,
    required this.userName,
  });

  final String userId;
  final String emoji;
  final String userName;

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      userId: json['userId'] as String,
      emoji: json['emoji'] as String,
      userName: json['userName'] as String? ?? 'User',
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatRoomId,
    required this.senderId,
    this.content,
    required this.messageType,
    this.mediaUrl,
    required this.createdAt,
    this.sender,
    this.parentMessageId,
    this.assignedUserId,
    this.parentMessage,
    this.assignedUser,
    this.isPinned = false,
    this.pinnedUntil,
    this.pollOptions = const [],
    this.pollVotes = const [],
    this.visibleTo = const [],
    this.reactions = const [],
    this.transcription,
  });

  final String id;
  final String chatRoomId;
  final String senderId;
  final String? content;
  final String messageType; // TEXT, IMAGE, VIDEO, DOCUMENT, POLL, VOICE
  final String? mediaUrl;
  final DateTime createdAt;
  final AuthUser? sender;
  final String? parentMessageId;
  final String? assignedUserId;
  final ChatMessage? parentMessage;
  final AuthUser? assignedUser;
  final bool isPinned;
  final DateTime? pinnedUntil;
  final List<String> pollOptions;
  final List<PollVote> pollVotes;
  final List<String> visibleTo;
  final List<MessageReaction> reactions;
  final String? transcription;

  /// Whether this message is a targeted private message (visible only to specific users)
  bool get isPrivateTargeted => visibleTo.isNotEmpty;

  /// Whether this message is an automated quiet hours reply
  bool get isAutoReply => isPrivateTargeted && (content?.startsWith('🌙') ?? false);

  /// Whether this is a voice message
  bool get isVoice => messageType == 'VOICE';

  bool get isCurrentlyPinned {
    if (!isPinned) return false;
    if (pinnedUntil == null) return true;
    return pinnedUntil!.isAfter(DateTime.now());
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      chatRoomId: json['chatRoomId'] as String,
      senderId: json['senderId'] as String,
      content: json['content'] as String?,
      messageType: json['messageType'] as String? ?? 'TEXT',
      mediaUrl: json['mediaUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      sender: json['sender'] != null
          ? AuthUser.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      parentMessageId: json['parentMessageId'] as String?,
      assignedUserId: json['assignedUserId'] as String?,
      parentMessage: json['parentMessage'] != null
          ? ChatMessage.fromJson(json['parentMessage'] as Map<String, dynamic>)
          : null,
      assignedUser: json['assignedUser'] != null
          ? AuthUser.fromJson(json['assignedUser'] as Map<String, dynamic>)
          : null,
      isPinned: json['isPinned'] as bool? ?? false,
      pinnedUntil: json['pinnedUntil'] != null ? DateTime.parse(json['pinnedUntil'] as String) : null,
      pollOptions: json['pollOptions'] != null
          ? (json['pollOptions'] as String).split(',').where((o) => o.isNotEmpty).toList()
          : const [],
      pollVotes: json['pollVotes'] != null
          ? (json['pollVotes'] as List<dynamic>)
              .map((e) => PollVote.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      visibleTo: _parseVisibleTo(json['visibleTo']),
      reactions: json['reactions'] != null && (json['reactions'] as String).isNotEmpty
          ? _parseReactions(json['reactions'] as String)
          : const [],
      transcription: json['transcription'] as String?,
    );
  }

  static List<MessageReaction> _parseReactions(String reactionsStr) {
    try {
      final decoded = jsonDecode(reactionsStr);
      if (decoded is List) {
        return decoded.map((e) => MessageReaction.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return const [];
  }

  static List<String> _parseVisibleTo(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value.cast<String>();
    }
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded.cast<String>();
      } catch (_) {}
    }
    return const [];
  }
}
