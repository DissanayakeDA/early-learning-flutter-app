class AppNotification {
  final String id;
  final String title;
  final String body;
  final bool read;
  final String type;
  final String? chatRoomId;
  final String? messageId;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.read,
    required this.type,
    this.chatRoomId,
    this.messageId,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      read: json['read'] as bool? ?? false,
      type: json['type'] as String? ?? 'INFO',
      chatRoomId: json['chatRoomId'] as String?,
      messageId: json['messageId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
