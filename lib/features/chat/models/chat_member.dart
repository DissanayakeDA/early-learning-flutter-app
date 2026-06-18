import '../../auth/data/models/auth_models.dart';

class ChatMember {
  const ChatMember({
    required this.id,
    required this.chatRoomId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.user,
  });

  final String id;
  final String chatRoomId;
  final String userId;
  final String role; // ADMIN, MEMBER
  final DateTime joinedAt;
  final AuthUser? user; // Using AuthUser from auth_models

  factory ChatMember.fromJson(Map<String, dynamic> json) {
    return ChatMember(
      id: json['id'] as String,
      chatRoomId: json['chatRoomId'] as String,
      userId: json['userId'] as String,
      role: json['role'] as String? ?? 'MEMBER',
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      user: json['user'] != null
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}
