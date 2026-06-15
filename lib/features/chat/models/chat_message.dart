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
  });

  final String id;
  final String chatRoomId;
  final String senderId;
  final String? content;
  final String messageType; // TEXT, IMAGE, VIDEO
  final String? mediaUrl;
  final DateTime createdAt;
  final AuthUser? sender;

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
    );
  }
}
