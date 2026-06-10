// Plain data models mirroring the JSON returned by the auth endpoints.

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    this.nickname,
    required this.gender,
    this.age,
    required this.gradeLevel,
    required this.preferredLanguage,
  });

  final String id;
  final String name;
  final String? nickname;
  final String gender;
  final int? age;
  final String gradeLevel;
  final String preferredLanguage;

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      nickname: json['nickname'] as String?,
      gender: json['gender'] as String? ?? 'MALE',
      age: json['age'] as int?,
      gradeLevel: json['gradeLevel'] as String? ?? 'NURSERY',
      preferredLanguage: json['preferredLanguage'] as String? ?? 'si-LK',
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.children = const [],
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final List<ChildProfile> children;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>? ?? const [];
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'PARENT',
      children: rawChildren
          .map((c) => ChildProfile.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AuthResult {
  const AuthResult({
    required this.message,
    required this.accessToken,
    required this.user,
  });

  final String message;
  final String accessToken;
  final AuthUser user;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      message: json['message'] as String? ?? 'Success',
      accessToken: json['accessToken'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

/// Thrown when the API responds with an error. [message] is already
/// human-friendly and safe to surface to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
