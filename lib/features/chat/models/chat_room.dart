import 'chat_member.dart';
import 'chat_message.dart';

class ChatRoom {
  const ChatRoom({
    required this.id,
    required this.name,
    this.description,
    this.profileImageUrl,
    this.isGroup = true,
    required this.createdAt,
    required this.updatedAt,
    this.members = const [],
    this.messages = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String? profileImageUrl;
  final bool isGroup;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatMember> members;
  final List<ChatMessage> messages;

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      isGroup: json['isGroup'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      members: (json['members'] as List<dynamic>?)
              ?.map((e) => ChatMember.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
