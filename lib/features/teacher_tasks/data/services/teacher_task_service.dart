import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';
import '../models/teacher_task_models.dart';

/// Talks to the NestJS /teacher-tasks endpoints backing the teacher to-do
/// list. Mirrors the auth/error handling used by the other feature services
/// (e.g. TeacherAnalysisService).
class TeacherTaskService {
  TeacherTaskService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// GET /teacher-tasks?from=YYYY-MM-DD&to=YYYY-MM-DD (inclusive window).
  Future<List<TeacherTask>> fetchTasks({
    required DateTime from,
    required DateTime to,
  }) async {
    final json = await _send(
      'GET',
      '/teacher-tasks?from=${_day(from)}&to=${_day(to)}',
    );
    final raw = (json as Map<String, dynamic>)['tasks'] as List<dynamic>?;
    return (raw ?? const [])
        .map((e) => TeacherTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /teacher-tasks
  Future<TeacherTask> createTask({
    required String title,
    required DateTime dueDate,
    String? description,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final json = await _send('POST', '/teacher-tasks', body: {
      'title': title,
      if (description != null && description.isNotEmpty)
        'description': description,
      'dueDate': _day(dueDate),
      'priority': priority.apiValue,
    });
    return _taskFrom(json);
  }

  /// PATCH /teacher-tasks/:id — pass only the fields being changed.
  Future<TeacherTask> updateTask(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? completed,
  }) async {
    final json = await _send('PATCH', '/teacher-tasks/$id', body: {
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (dueDate != null) 'dueDate': _day(dueDate),
      if (priority != null) 'priority': priority.apiValue,
      if (completed != null) 'completed': completed,
    });
    return _taskFrom(json);
  }

  /// DELETE /teacher-tasks/:id
  Future<void> deleteTask(String id) async {
    await _send('DELETE', '/teacher-tasks/$id');
  }

  // ── Internals ──────────────────────────────────────────────────────────────

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  TeacherTask _taskFrom(dynamic json) => TeacherTask.fromJson(
      (json as Map<String, dynamic>)['task'] as Map<String, dynamic>);

  Future<dynamic> _send(String method, String path,
      {Map<String, dynamic>? body}) async {
    final token = await _authService.readToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      response = await http.Response.fromStream(
        await _client.send(request).timeout(ApiConfig.timeout),
      );
    } on TimeoutException {
      throw const TaskException(
        'සේවාදායකය ප්‍රතිචාර නොදැක්වීය. (Server timed out — is it running?)',
      );
    } catch (_) {
      throw const TaskException(
        'සම්බන්ධ විය නොහැක. ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කරන්න.\n'
        '(Could not reach the server.)',
      );
    }
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final message = decoded is Map<String, dynamic> ? decoded['message'] : null;
    if (message is String) throw TaskException(message);
    if (message is List) {
      throw TaskException(message.map((e) => e.toString()).join('\n'));
    }
    throw TaskException('Something went wrong (HTTP ${response.statusCode}).');
  }
}

class TaskException implements Exception {
  const TaskException(this.message);
  final String message;

  @override
  String toString() => message;
}
