// Models for the teacher to-do list (mirrors the /teacher-tasks API).

enum TaskPriority { low, medium, high }

TaskPriority taskPriorityFromApi(String? raw) {
  switch (raw) {
    case 'LOW':
      return TaskPriority.low;
    case 'HIGH':
      return TaskPriority.high;
    default:
      return TaskPriority.medium;
  }
}

extension TaskPriorityApi on TaskPriority {
  String get apiValue {
    switch (this) {
      case TaskPriority.low:
        return 'LOW';
      case TaskPriority.medium:
        return 'MEDIUM';
      case TaskPriority.high:
        return 'HIGH';
    }
  }
}

class TeacherTask {
  const TeacherTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.priority,
    required this.completed,
    this.description,
  });

  final String id;
  final String title;
  final String? description;

  /// Calendar day the task is due (local, time-of-day is always midnight).
  final DateTime dueDate;
  final TaskPriority priority;
  final bool completed;

  factory TeacherTask.fromJson(Map<String, dynamic> json) {
    // The API stores a DATE column; take just the day part so timezones
    // can never shift a task into a neighbouring day.
    final rawDate = (json['dueDate'] as String? ?? '').split('T').first;
    final parsed = DateTime.tryParse(rawDate) ?? DateTime.now();
    return TeacherTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      dueDate: DateTime(parsed.year, parsed.month, parsed.day),
      priority: taskPriorityFromApi(json['priority'] as String?),
      completed: json['completed'] as bool? ?? false,
    );
  }
}
