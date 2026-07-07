import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_room.dart';
import '../../models/notification.dart';
import '../../models/scheduled_message.dart';

/// Handles Chat REST APIs and WebSocket connection
class ChatService {
  ChatService({
    http.Client? client,
    AuthService? authService,
  })  : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  io.Socket? _socket;
  String? _currentRoomId;

  // Streams for UI to listen to
  final _messageController = StreamController<ChatMessage>.broadcast();
  final _notificationController = StreamController<AppNotification>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final _messagePinController = StreamController<ChatMessage>.broadcast();
  final _messageUnpinController = StreamController<String>.broadcast();
  final _roomUpdatedController = StreamController<ChatRoom>.broadcast();

  Stream<ChatMessage> get onMessageReceived => _messageController.stream;
  Stream<AppNotification> get onNotificationReceived => _notificationController.stream;
  Stream<String> get onError => _errorController.stream;
  Stream<ChatMessage> get onMessagePinned => _messagePinController.stream;
  Stream<String> get onMessageUnpinned => _messageUnpinController.stream;
  Stream<ChatRoom> get onRoomUpdated => _roomUpdatedController.stream;

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
      };

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      ..._jsonHeaders,
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── WebSocket Connection ──────────────────────────────────────────────────

  Future<void> connect() async {
    if (_socket?.connected == true) return;

    final token = await _authService.readToken();
    if (token == null) {
      _errorController.add('Not authenticated. Cannot connect to chat.');
      return;
    }

    // Connect to NestJS namespace '/chat'
    final wsUrl = '${ApiConfig.baseUrl.replaceAll('/api', '')}/chat';
    final completer = Completer<void>();

    _socket = io.io(
      wsUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setQuery({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('WebSocket connected successfully to namespace /chat');
      _socket!.emit('registerUser');
      if (_currentRoomId != null) {
        _socket!.emit('joinRoom', {'chatRoomId': _currentRoomId});
        debugPrint('WebSocket automatically joined room: $_currentRoomId');
      }
      if (!completer.isCompleted) completer.complete();
    });

    _socket!.onDisconnect((data) {
      debugPrint('WebSocket disconnected: $data');
    });

    _socket!.onConnectError((data) {
      debugPrint('WebSocket connect_error: $data');
      _errorController.add('WebSocket connection error: $data');
      if (!completer.isCompleted) completer.completeError(data);
    });

    _socket!.on('connect_timeout', (data) {
      debugPrint('WebSocket connect_timeout: $data');
      _errorController.add('WebSocket connection timeout: $data');
      if (!completer.isCompleted) completer.completeError('Connection timeout');
    });

    _socket!.on('message', (data) {
      debugPrint('WebSocket received message event: $data');
      try {
        final message = ChatMessage.fromJson(data as Map<String, dynamic>);
        _messageController.add(message);
      } catch (e) {
        debugPrint('Error parsing newMessage: $e');
      }
    });

    _socket!.on('pollUpdated', (data) {
      debugPrint('WebSocket received pollUpdated event: $data');
      try {
        final message = ChatMessage.fromJson(data as Map<String, dynamic>);
        _messageController.add(message);
      } catch (e) {
        debugPrint('Error parsing pollUpdated: $e');
      }
    });

    _socket!.on('messagePinned', (data) {
      try {
        final message = ChatMessage.fromJson(data as Map<String, dynamic>);
        _messagePinController.add(message);
      } catch (e) {
        debugPrint('Error parsing messagePinned: $e');
      }
    });

    _socket!.on('messageUnpinned', (data) {
      try {
        final messageId = data['messageId'] as String;
        _messageUnpinController.add(messageId);
      } catch (e) {
        debugPrint('Error parsing messageUnpinned: $e');
      }
    });

    _socket!.on('messageReacted', (data) {
      debugPrint('WebSocket received messageReacted event: $data');
      try {
        final message = ChatMessage.fromJson(data as Map<String, dynamic>);
        _messageController.add(message);
      } catch (e) {
        debugPrint('Error parsing messageReacted: $e');
      }
    });

    _socket!.on('notification', (data) {
      debugPrint('WebSocket received notification event: $data');
      try {
        final notification = AppNotification.fromJson(data as Map<String, dynamic>);
        _notificationController.add(notification);
      } catch (e) {
        debugPrint('Error parsing notification: $e');
      }
    });

    _socket!.on('roomUpdated', (data) {
      debugPrint('WebSocket received roomUpdated event: $data');
      try {
        final room = ChatRoom.fromJson(data as Map<String, dynamic>);
        _roomUpdatedController.add(room);
      } catch (e) {
        debugPrint('Error parsing roomUpdated: $e');
      }
    });

    _socket!.on('error', (data) {
      debugPrint('WebSocket error event: $data');
      final msg = data is Map ? data['message'] : data.toString();
      _errorController.add(msg?.toString() ?? 'Unknown WebSocket error');
    });

    _socket!.connect();
    return completer.future;
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void dispose() {
    disconnect();
    _messageController.close();
    _errorController.close();
    _notificationController.close();
    _messagePinController.close();
    _messageUnpinController.close();
    _roomUpdatedController.close();
  }

  // ── WebSocket Emits ──────────────────────────────────────────────────────

  void joinRoom(String roomId) {
    _currentRoomId = roomId;
    if (_socket?.connected == true) {
      _socket!.emit('joinRoom', {'chatRoomId': roomId});
      debugPrint('WebSocket explicitly joined room: $roomId');
    } else {
      debugPrint('WebSocket not connected yet, queued room join: $roomId');
    }
  }

  void leaveRoom(String roomId) {
    if (_currentRoomId == roomId) {
      _currentRoomId = null;
    }
    if (_socket?.connected == true) {
      _socket!.emit('leaveRoom', {'chatRoomId': roomId});
      debugPrint('WebSocket left room: $roomId');
    }
  }

  void sendMessage({
    required String roomId,
    String? content,
    String messageType = 'TEXT',
    String? mediaUrl,
    String? parentMessageId,
    String? assignedUserId,
    String? pollOptions,
    List<String>? visibleTo,
    String? transcription,
  }) {
    if (_socket?.connected == true) {
      _socket!.emit('sendMessage', {
        'chatRoomId': roomId,
        if (content != null) 'content': content,
        'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
        if (parentMessageId != null) 'parentMessageId': parentMessageId,
        if (assignedUserId != null) 'assignedUserId': assignedUserId,
        if (pollOptions != null) 'pollOptions': pollOptions,
        if (visibleTo != null && visibleTo.isNotEmpty) 'visibleTo': jsonEncode(visibleTo),
        if (transcription != null) 'transcription': transcription,
      });
    } else {
      _errorController.add('Not connected to chat server.');
    }
  }

  Future<Map<String, dynamic>> transcribeAndUploadVoice({
    required String filepath,
    required String filename,
  }) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/transcribe');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = headers['Authorization'] ?? '';

    final ext = filename.split('.').last.toLowerCase();
    final mediaType = (ext == 'm4a' || ext == 'mp4')
        ? MediaType('audio', 'x-m4a')
        : (ext == 'mp3')
            ? MediaType('audio', 'mpeg')
            : MediaType('audio', ext);

    request.files.add(await http.MultipartFile.fromPath(
      'file',
      filepath,
      filename: filename,
      contentType: mediaType,
    ));

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to transcribe and upload voice note');
  }

  void votePoll({required String messageId, required String option}) {
    if (_socket?.connected == true) {
      _socket!.emit('votePoll', {
        'messageId': messageId,
        'option': option,
      });
      debugPrint('WebSocket emitted votePoll: $messageId -> $option');
    } else {
      _errorController.add('Not connected to chat server.');
    }
  }

  void reactMessage({required String messageId, required String? emoji}) {
    if (_socket?.connected == true) {
      _socket!.emit('reactMessage', {
        'messageId': messageId,
        'emoji': emoji,
      });
      debugPrint('WebSocket emitted reactMessage: $messageId -> $emoji');
    } else {
      _errorController.add('Not connected to chat server.');
    }
  }

  // ── REST API Endpoints ────────────────────────────────────────────────────

  Future<List<ChatRoom>> getChatGroups() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => ChatRoom.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load chat groups');
  }

  Future<ChatRoom> getGroupInfo(String id) async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$id/info'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load group info');
  }

  Future<List<ChatMessage>> getGroupMessages(String id) async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$id/messages'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load messages');
  }

  Future<ChatMessage> togglePinMessage(String roomId, String messageId) async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$roomId/messages/$messageId/toggle-pin'),
      headers: headers,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ChatMessage.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to toggle pin message');
  }

  Future<ChatRoom> createGroup({
    required String name,
    String? description,
    required List<String> memberUserIds,
  }) async {
    final headers = await _authHeaders();
    final body = {
      'name': name.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'memberIds': memberUserIds,
    };

    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 201) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create group');
  }

  Future<void> leaveGroup(String id) async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$id/leave'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to leave group');
    }
  }

  Future<void> updateGroupProfileImage(String id, String profileImageUrl) async {
    final headers = await _authHeaders();
    final body = {'profileImageUrl': profileImageUrl};

    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$id/profile-image'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to update group profile image');
    }
  }

  Future<List<AuthUser>> getParents() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/users/parents'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final raw = json['parents'] as List<dynamic>? ?? const [];
      return raw.map((e) => AuthUser.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load parents');
  }

  Future<String> uploadMedia({Uint8List? bytes, String? filepath, required String filename}) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = headers['Authorization'] ?? '';

    if (bytes != null) {
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    } else if (filepath != null) {
      request.files.add(await http.MultipartFile.fromPath('file', filepath, filename: filename));
    } else {
      throw Exception('Either bytes or filepath must be provided');
    }

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return decoded['url'] as String;
    }
    throw Exception('Failed to upload media');
  }

  Future<List<AuthUser>> getChatContacts() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/contacts'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => AuthUser.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load chat contacts');
  }

  Future<ChatRoom> createDirectChat(String targetUserId) async {
    final headers = await _authHeaders();
    final body = {'targetUserId': targetUserId};
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/direct'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create direct chat');
  }

  Future<ChatRoom> createPrivateNoteChat(String targetUserId, bool requiresReply) async {
    final headers = await _authHeaders();
    final body = {
      'targetUserId': targetUserId,
      'requiresReply': requiresReply,
    };
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/private-note'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create private note chat');
  }

  Future<void> markRoomAsSeen(String roomId) async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/rooms/$roomId/seen'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to mark room as seen');
    }
  }

  Future<List<AppNotification>> getNotifications() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/notifications'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load notifications');
  }

  Future<int> getUnreadNotificationCount() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/notifications/unread-count'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['count'] as int? ?? 0;
    }
    return 0;
  }

  Future<void> markAllNotificationsRead() async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/notifications/read-all'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to mark all notifications as read');
    }
  }

  Future<void> markNotificationRead(String id) async {
    final headers = await _authHeaders();
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/notifications/$id/read'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to mark notification as read');
    }
  }

  Future<AuthUser> updateChatNickname(String chatNickname) async {
    final headers = await _authHeaders();
    final body = {'chatNickname': chatNickname};
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/nickname'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return AuthUser.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update chat nickname');
  }

  Future<List<AuthUser>> getPotentialTeachers() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/potential-teachers'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => AuthUser.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load potential teachers');
  }

  Future<List<AuthUser>> getPotentialParents() async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/potential-parents'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => AuthUser.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load potential parents');
  }

  Future<ChatRoom> addGroupMembers(String roomId, List<String> memberIds) async {
    final headers = await _authHeaders();
    final body = {'memberIds': memberIds};
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$roomId/members'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to add group members');
  }

  Future<void> deleteGroup(String chatRoomId) async {
    final headers = await _authHeaders();
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$chatRoomId'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete group');
    }
  }

  Future<void> removeGroupMember(String chatRoomId, String userId) async {
    final headers = await _authHeaders();
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$chatRoomId/members/$userId'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to remove group member');
    }
  }

  Future<ChatRoom> updateGroupInfo(String chatRoomId, String name, String? description) async {
    final headers = await _authHeaders();
    final body = {
      'name': name.trim(),
      if (description != null) 'description': description.trim(),
    };
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/groups/$chatRoomId/info'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ChatRoom.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update group details');
  }

  Future<List<ScheduledMessage>> getScheduledMessages(String chatRoomId) async {
    final headers = await _authHeaders();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/rooms/$chatRoomId/scheduled'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((e) => ScheduledMessage.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load scheduled messages');
  }

  Future<ScheduledMessage> createScheduledMessage({
    required String chatRoomId,
    String? content,
    required DateTime scheduledFor,
    String messageType = 'TEXT',
    String? mediaUrl,
  }) async {
    final headers = await _authHeaders();
    final body = {
      if (content != null) 'content': content,
      'scheduledFor': scheduledFor.toIso8601String(),
      'messageType': messageType,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
    };

    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/rooms/$chatRoomId/scheduled'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ScheduledMessage.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to schedule message');
  }

  Future<void> deleteScheduledMessage(String id) async {
    final headers = await _authHeaders();
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}/chat/scheduled/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete scheduled message');
    }
  }

  Future<void> deleteRoom(String id) async {
    final headers = await _authHeaders();
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}/chat/rooms/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete chat room');
    }
  }

  Future<void> deleteAllInboxRooms() async {
    final headers = await _authHeaders();
    final response = await _client.delete(
      Uri.parse('${ApiConfig.baseUrl}/chat/rooms-all-inbox'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete all inbox chat rooms');
    }
  }
}
