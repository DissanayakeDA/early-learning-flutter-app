// Plain data models mirroring the JSON returned by the auth endpoints.

/// A preschool/institute a child can be linked to and a teacher belongs to.
class Institute {
  const Institute({required this.id, required this.name});

  final String id;
  final String name;

  factory Institute.fromJson(Map<String, dynamic> json) {
    return Institute(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    this.nickname,
    required this.gender,
    this.age,
    required this.gradeLevel,
    required this.preferredLanguage,
    this.instituteId,
  });

  final String id;
  final String name;
  final String? nickname;
  final String gender;
  final int? age;
  final String gradeLevel;
  final String preferredLanguage;
  final String? instituteId;

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      nickname: json['nickname'] as String?,
      gender: json['gender'] as String? ?? 'MALE',
      age: json['age'] as int?,
      gradeLevel: json['gradeLevel'] as String? ?? 'NURSERY',
      preferredLanguage: json['preferredLanguage'] as String? ?? 'si-LK',
      instituteId: json['instituteId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (nickname != null) 'nickname': nickname,
        'gender': gender,
        if (age != null) 'age': age,
        'gradeLevel': gradeLevel,
        'preferredLanguage': preferredLanguage,
        if (instituteId != null) 'instituteId': instituteId,
      };
}

/// One row of a teacher's uploaded enrolment roster (GET /students).
class RosterStudent {
  const RosterStudent({
    required this.id,
    required this.studentId,
    required this.name,
    this.parentName,
    this.parentPhone,
    this.email,
  });

  final String id;
  final String studentId;
  final String name;
  final String? parentName;
  final String? parentPhone;
  final String? email;

  factory RosterStudent.fromJson(Map<String, dynamic> json) {
    return RosterStudent(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      name: json['name'] as String,
      parentName: json['parentName'] as String?,
      parentPhone: json['parentPhone'] as String?,
      email: json['email'] as String?,
    );
  }
}

/// A teacher account as returned by the teacher/admin endpoints.
class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.maxChildren,
    this.instituteId,
    this.instituteName,
    this.profileImageUrl,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final int maxChildren;
  final String? instituteId;
  final String? instituteName;
  final String? profileImageUrl;

  factory Teacher.fromJson(Map<String, dynamic> json) {
    final institute = json['institute'] as Map<String, dynamic>?;
    return Teacher(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      maxChildren: (json['maxChildren'] as num?)?.toInt() ?? 0,
      instituteId: json['instituteId'] as String?,
      instituteName: institute?['name'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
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
    this.chatNickname,
    this.profileImageUrl,
    this.children = const [],
    this.maxChildren,
    this.instituteId,
    this.instituteName,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? chatNickname;
  final String? profileImageUrl;
  final List<ChildProfile> children;

  // Teacher-only fields (null for parents/super admins).
  final int? maxChildren;
  final String? instituteId;
  final String? instituteName;

  bool get isParent => role == 'PARENT';
  bool get isTeacher => role == 'TEACHER';
  bool get isInstituteAdmin => role == 'INSTITUTE_ADMIN';
  bool get isSuperAdmin => role == 'SUPER_ADMIN';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>? ?? const [];
    final institute = json['institute'] as Map<String, dynamic>?;
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'PARENT',
      chatNickname: json['chatNickname'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      children: rawChildren
          .map((c) => ChildProfile.fromJson(c as Map<String, dynamic>))
          .toList(),
      maxChildren: (json['maxChildren'] as num?)?.toInt(),
      instituteId: json['instituteId'] as String?,
      instituteName: institute?['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        if (phone != null) 'phone': phone,
        'role': role,
        if (chatNickname != null) 'chatNickname': chatNickname,
        if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
        'children': children.map((c) => c.toJson()).toList(),
        if (maxChildren != null) 'maxChildren': maxChildren,
        if (instituteId != null) 'instituteId': instituteId,
        if (instituteName != null) 'institute': {'name': instituteName},
      };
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

/// Returned by `register-parent`: the account was created in Cognito and a
/// verification code was emailed, but there is no session yet. The client
/// collects the code and calls `confirm` to finish signing in.
class PendingConfirmation {
  const PendingConfirmation({required this.email, required this.message});

  final String email;
  final String message;

  factory PendingConfirmation.fromJson(Map<String, dynamic> json) {
    return PendingConfirmation(
      email: json['email'] as String? ?? '',
      message: json['message'] as String? ?? 'Verification code sent',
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

/// Thrown by [login] when the credentials are valid but the email has not been
/// verified. The UI should route the user to the confirm-code screen. Carries
/// the [email] so that screen can prefill it and resend the code.
class EmailNotConfirmedException extends AuthException {
  const EmailNotConfirmedException(this.email, [String? message])
      : super(message ?? 'Email address has not been verified');

  final String email;
}
