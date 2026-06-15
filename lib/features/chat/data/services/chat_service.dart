import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../models/chat_message.dart';
import '../../models/chat_room.dart';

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

  // Streams for UI to listen to
  final _messageController = StreamController<ChatMessage>.broadcast();
  Stream<ChatMessage> get onMessageReceived => _messageController.stream;

  final _errorController = StreamController<String>.broadcast();
  Stream<String> get onError => _errorController.stream;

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

    _socket = io.io(
      wsUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('WebSocket connected');
    });

    _socket!.onDisconnect((_) {
      debugPrint('WebSocket disconnected');
    });

    _socket!.on('newMessage', (data) {
      try {
        final message = ChatMessage.fromJson(data as Map<String, dynamic>);
        _messageController.add(message);
      } catch (e) {
        debugPrint('Error parsing newMessage: $e');
      }
    });

    _socket!.on('error', (data) {
      final msg = data is Map ? data['message'] : data.toString();
      _errorController.add(msg?.toString() ?? 'Unknown WebSocket error');
    });

    _socket!.connect();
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
  }

  // ── WebSocket Emits ──────────────────────────────────────────────────────

  void joinRoom(String roomId) {
    if (_socket?.connected == true) {
      _socket!.emit('joinRoom', {'roomId': roomId});
    }
  }

  void leaveRoom(String roomId) {
    if (_socket?.connected == true) {
      _socket!.emit('leaveRoom', {'roomId': roomId});
    }
  }

  void sendMessage({
    required String roomId,
    String? content,
    String messageType = 'TEXT',
    String? mediaUrl,
  }) {
    if (_socket?.connected == true) {
      _socket!.emit('sendMessage', {
        'roomId': roomId,
        if (content != null) 'content': content,
        'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
      });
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

  Future<ChatRoom> createGroup({
    required String name,
    String? description,
    required List<String> memberUserIds,
  }) async {
    final headers = await _authHeaders();
    final body = {
      'name': name.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'memberUserIds': memberUserIds,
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

  Future<String> uploadMedia(Uint8List bytes, String filename) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('${ApiConfig.baseUrl}/chat/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = headers['Authorization'] ?? ''
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return decoded['url'] as String;
    }
    throw Exception('Failed to upload media');
  }
}
