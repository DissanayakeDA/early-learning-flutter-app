// Models for the teacher attendance feature. These mirror the JSON returned
// by the NestJS `/attendance/*` endpoints.

/// Attendance status values as the API sends them.
class AttendanceStatus {
  static const present = 'PRESENT';
  static const absent = 'ABSENT';
  static const late = 'LATE';
}

/// One child on the day register, with their mark for the selected day
/// (null when the teacher hasn't marked them yet).
class RosterStudent {
  const RosterStudent({
    required this.id,
    required this.name,
    this.nickname,
    this.age,
    this.studentId,
    this.status,
  });

  final String id;
  final String name;
  final String? nickname;
  final int? age;
  final String? studentId;

  /// 'PRESENT' | 'ABSENT' | 'LATE' | null (unmarked).
  final String? status;

  String get displayName =>
      (nickname != null && nickname!.isNotEmpty) ? nickname! : name;

  RosterStudent withStatus(String? status) => RosterStudent(
        id: id,
        name: name,
        nickname: nickname,
        age: age,
        studentId: studentId,
        status: status,
      );

  factory RosterStudent.fromJson(Map<String, dynamic> json) => RosterStudent(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        nickname: json['nickname'] as String?,
        age: (json['age'] as num?)?.toInt(),
        studentId: json['studentId'] as String?,
        status: json['status'] as String?,
      );
}

/// The day's headline counts shown above the register.
class DaySummary {
  const DaySummary({
    required this.total,
    required this.present,
    required this.absent,
    required this.late,
    required this.unmarked,
  });

  final int total;
  final int present;
  final int absent;
  final int late;
  final int unmarked;

  factory DaySummary.fromJson(Map<String, dynamic> json) => DaySummary(
        total: (json['total'] as num?)?.toInt() ?? 0,
        present: (json['present'] as num?)?.toInt() ?? 0,
        absent: (json['absent'] as num?)?.toInt() ?? 0,
        late: (json['late'] as num?)?.toInt() ?? 0,
        unmarked: (json['unmarked'] as num?)?.toInt() ?? 0,
      );
}

/// GET /attendance/roster — the full register for one calendar day.
class DayRoster {
  const DayRoster({
    required this.date,
    required this.students,
    required this.summary,
  });

  /// YYYY-MM-DD.
  final String date;
  final List<RosterStudent> students;
  final DaySummary summary;

  factory DayRoster.fromJson(Map<String, dynamic> json) => DayRoster(
        date: json['date'] as String? ?? '',
        students: ((json['students'] as List<dynamic>?) ?? const [])
            .map((e) => RosterStudent.fromJson(e as Map<String, dynamic>))
            .toList(),
        summary: DaySummary.fromJson(
            (json['summary'] as Map<String, dynamic>?) ?? const {}),
      );
}

/// One marked day in the child's attendance series.
class AttendanceDay {
  const AttendanceDay({required this.date, required this.status});

  /// YYYY-MM-DD.
  final String date;

  /// 'PRESENT' | 'ABSENT' | 'LATE'.
  final String status;

  DateTime get day => DateTime.parse(date);

  factory AttendanceDay.fromJson(Map<String, dynamic> json) => AttendanceDay(
        date: json['date'] as String? ?? '',
        status: json['status'] as String? ?? '',
      );
}

/// One Monday-keyed week of the attendance-rate trend.
class WeeklyAttendance {
  const WeeklyAttendance({
    required this.weekStart,
    required this.present,
    required this.late,
    required this.absent,
    required this.marked,
    this.ratePercent,
  });

  final String weekStart;
  final int present;
  final int late;
  final int absent;
  final int marked;

  /// null when nothing was marked that week (a gap, not a 0).
  final int? ratePercent;

  factory WeeklyAttendance.fromJson(Map<String, dynamic> json) =>
      WeeklyAttendance(
        weekStart: json['weekStart'] as String? ?? '',
        present: (json['present'] as num?)?.toInt() ?? 0,
        late: (json['late'] as num?)?.toInt() ?? 0,
        absent: (json['absent'] as num?)?.toInt() ?? 0,
        marked: (json['marked'] as num?)?.toInt() ?? 0,
        ratePercent: (json['ratePercent'] as num?)?.toInt(),
      );
}

/// Attendance headline numbers for the insight header.
class AttendanceSummary {
  const AttendanceSummary({
    required this.markedDays,
    required this.present,
    required this.late,
    required this.absent,
    required this.attendanceRatePercent,
    required this.currentStreak,
  });

  final int markedDays;
  final int present;
  final int late;
  final int absent;
  final int attendanceRatePercent;
  final int currentStreak;

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) =>
      AttendanceSummary(
        markedDays: (json['markedDays'] as num?)?.toInt() ?? 0,
        present: (json['present'] as num?)?.toInt() ?? 0,
        late: (json['late'] as num?)?.toInt() ?? 0,
        absent: (json['absent'] as num?)?.toInt() ?? 0,
        attendanceRatePercent:
            (json['attendanceRatePercent'] as num?)?.toInt() ?? 0,
        currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      );
}

/// Completion standing in one feature area (math, sel, healthy_me, …).
class SourceCompletion {
  const SourceCompletion({
    required this.source,
    required this.total,
    required this.completed,
    required this.percent,
  });

  final String source;
  final int total;
  final int completed;
  final int percent;

  factory SourceCompletion.fromJson(Map<String, dynamic> json) =>
      SourceCompletion(
        source: json['source'] as String? ?? '',
        total: (json['total'] as num?)?.toInt() ?? 0,
        completed: (json['completed'] as num?)?.toInt() ?? 0,
        percent: (json['percent'] as num?)?.toInt() ?? 0,
      );
}

/// Activities completed in one Monday-keyed week.
class WeeklyCompletion {
  const WeeklyCompletion({required this.weekStart, required this.count});

  final String weekStart;
  final int count;

  factory WeeklyCompletion.fromJson(Map<String, dynamic> json) =>
      WeeklyCompletion(
        weekStart: json['weekStart'] as String? ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
      );
}

/// GET /attendance/students/:id/insights — everything the graphs need.
class ChildInsights {
  const ChildInsights({
    required this.childName,
    required this.windowFrom,
    required this.windowTo,
    required this.windowDays,
    required this.attendanceSummary,
    required this.daily,
    required this.weekly,
    required this.totalActivities,
    required this.totalCompleted,
    required this.completionPercent,
    required this.bySource,
    required this.weeklyCompletions,
    required this.totalPlays,
    required this.totalTimeSeconds,
  });

  final String childName;
  final String windowFrom;
  final String windowTo;
  final int windowDays;

  final AttendanceSummary attendanceSummary;
  final List<AttendanceDay> daily;
  final List<WeeklyAttendance> weekly;

  final int totalActivities;
  final int totalCompleted;
  final int completionPercent;
  final List<SourceCompletion> bySource;
  final List<WeeklyCompletion> weeklyCompletions;
  final int totalPlays;
  final int totalTimeSeconds;

  factory ChildInsights.fromJson(Map<String, dynamic> json) {
    final child = (json['child'] as Map<String, dynamic>?) ?? const {};
    final window = (json['window'] as Map<String, dynamic>?) ?? const {};
    final attendance =
        (json['attendance'] as Map<String, dynamic>?) ?? const {};
    final activity = (json['activity'] as Map<String, dynamic>?) ?? const {};
    final totals = (activity['totals'] as Map<String, dynamic>?) ?? const {};
    final usage = (activity['usage'] as Map<String, dynamic>?) ?? const {};

    return ChildInsights(
      childName: child['name'] as String? ?? '',
      windowFrom: window['from'] as String? ?? '',
      windowTo: window['to'] as String? ?? '',
      windowDays: (window['days'] as num?)?.toInt() ?? 0,
      attendanceSummary: AttendanceSummary.fromJson(
          (attendance['summary'] as Map<String, dynamic>?) ?? const {}),
      daily: ((attendance['daily'] as List<dynamic>?) ?? const [])
          .map((e) => AttendanceDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      weekly: ((attendance['weekly'] as List<dynamic>?) ?? const [])
          .map((e) => WeeklyAttendance.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalActivities: (totals['activities'] as num?)?.toInt() ?? 0,
      totalCompleted: (totals['completed'] as num?)?.toInt() ?? 0,
      completionPercent: (totals['completionPercent'] as num?)?.toInt() ?? 0,
      bySource: ((activity['bySource'] as List<dynamic>?) ?? const [])
          .map((e) => SourceCompletion.fromJson(e as Map<String, dynamic>))
          .toList(),
      weeklyCompletions:
          ((activity['weeklyCompletions'] as List<dynamic>?) ?? const [])
              .map((e) => WeeklyCompletion.fromJson(e as Map<String, dynamic>))
              .toList(),
      totalPlays: (usage['totalPlays'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (usage['totalTimeSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}
