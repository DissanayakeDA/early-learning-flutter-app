import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/api_config.dart';
import '../../../auth/data/services/auth_service.dart';

class QuietHoursConfig {
  final bool isEnabled;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String? autoReplyMsg;

  const QuietHoursConfig({
    required this.isEnabled,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    this.autoReplyMsg,
  });

  factory QuietHoursConfig.fromJson(Map<String, dynamic> json) {
    return QuietHoursConfig(
      isEnabled: json['isEnabled'] as bool? ?? false,
      startHour: json['startHour'] as int? ?? 18,
      startMinute: json['startMinute'] as int? ?? 0,
      endHour: json['endHour'] as int? ?? 7,
      endMinute: json['endMinute'] as int? ?? 0,
      autoReplyMsg: json['autoReplyMsg'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'isEnabled': isEnabled,
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
        if (autoReplyMsg != null) 'autoReplyMsg': autoReplyMsg,
      };

  /// Formats time as e.g. "6:00 PM"
  static String formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }

  String get startTimeLabel => formatTime(startHour, startMinute);
  String get endTimeLabel => formatTime(endHour, endMinute);
}

class QuietHoursService {
  QuietHoursService({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Get the current teacher's quiet hours settings
  Future<QuietHoursConfig> getMyQuietHours() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/chat/quiet-hours'),
      headers: await _authHeaders(),
    );
    if (response.statusCode == 200) {
      return QuietHoursConfig.fromJson(jsonDecode(response.body));
    }
    // Return defaults if not set
    return const QuietHoursConfig(
      isEnabled: false,
      startHour: 18,
      startMinute: 0,
      endHour: 7,
      endMinute: 0,
    );
  }

  /// Save the teacher's quiet hours settings
  Future<QuietHoursConfig> setMyQuietHours(QuietHoursConfig config) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/chat/quiet-hours'),
      headers: await _authHeaders(),
      body: jsonEncode(config.toJson()),
    );
    if (response.statusCode == 200) {
      return QuietHoursConfig.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to save quiet hours: ${response.body}');
  }

  /// Check if a given teacher userId is currently in quiet hours
  Future<bool> isTeacherInQuietHours(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/chat/users/$userId/quiet-hours-status'),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['isInQuietHours'] as bool? ?? false;
      }
    } catch (_) {}
    return false;
  }
}
