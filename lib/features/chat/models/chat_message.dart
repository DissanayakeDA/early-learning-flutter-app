import '../../auth/data/models/auth_models.dart';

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
  });

  final String id;
  final String chatRoomId;
  final String senderId;
  final String? content;
  final String messageType; // TEXT, IMAGE, VIDEO, DOCUMENT
  final String? mediaUrl;
  final DateTime createdAt;
  final AuthUser? sender;
  final String? parentMessageId;
  final String? assignedUserId;
  final ChatMessage? parentMessage;
  final AuthUser? assignedUser;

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
    );
  }
}
