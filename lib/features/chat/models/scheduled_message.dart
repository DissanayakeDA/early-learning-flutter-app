class ScheduledMessage {
  const ScheduledMessage({
    required this.id,
    required this.chatRoomId,
    required this.senderId,
    this.content,
    required this.messageType,
    this.mediaUrl,
    required this.scheduledFor,
    required this.isSent,
    required this.createdAt,
  });

  final String id;
  final String chatRoomId;
  final String senderId;
  final String? content;
  final String messageType; // TEXT, IMAGE, etc.
  final String? mediaUrl;
  final DateTime scheduledFor;
  final bool isSent;
  final DateTime createdAt;

  factory ScheduledMessage.fromJson(Map<String, dynamic> json) {
    return ScheduledMessage(
      id: json['id'] as String,
      chatRoomId: json['chatRoomId'] as String,
      senderId: json['senderId'] as String,
      content: json['content'] as String?,
      messageType: json['messageType'] as String? ?? 'TEXT',
      mediaUrl: json['mediaUrl'] as String?,
      scheduledFor: DateTime.parse(json['scheduledFor'] as String),
      isSent: json['isSent'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
