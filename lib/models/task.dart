import 'package:material_ui/material_ui.dart';

enum Priority { low, medium, high }

/// A study subject with its own colour and icon.
class Subject {
  const Subject(this.name, this.icon, this.color);

  final String name;
  final IconData icon;
  final Color color;
}

class Subjects {
  Subjects._();

  static const all = <Subject>[
    Subject('Math', Icons.calculate_rounded, Color(0xFF6C6FE0)),
    Subject('Science', Icons.science_rounded, Color(0xFF3DB38B)),
    Subject('English', Icons.menu_book_rounded, Color(0xFFF5922A)),
    Subject('History', Icons.account_balance_rounded, Color(0xFFB5651D)),
    Subject('Art', Icons.palette_rounded, Color(0xFFE5558A)),
    Subject('Other', Icons.bookmark_rounded, Color(0xFF7A8794)),
  ];

  static Subject byName(String name) =>
      all.firstWhere((s) => s.name == name, orElse: () => all.last);
}

/// A single study task. Instances are immutable; use [copyWith] to change one.
class Task {
  Task({
    required this.id,
    required this.title,
    required this.dueAt,
    this.notes = '',
    this.subject = 'Other',
    this.priority = Priority.medium,
    this.done = false,
    this.durationMinutes = 60,
    this.focusMinutes = 0,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static int _counter = 0;

  /// A unique id, good enough for on-device storage.
  static String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';

  final String id;
  final String title;
  final String notes;
  final String subject;
  final DateTime dueAt;
  final Priority priority;
  final bool done;

  /// Planned study time for this task.
  final int durationMinutes;

  /// Time actually spent in focus sessions.
  final int focusMinutes;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isOverdue => !done && dueAt.isBefore(DateTime.now());

  Task copyWith({
    String? title,
    String? notes,
    String? subject,
    DateTime? dueAt,
    Priority? priority,
    bool? done,
    int? durationMinutes,
    int? focusMinutes,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      subject: subject ?? this.subject,
      dueAt: dueAt ?? this.dueAt,
      priority: priority ?? this.priority,
      done: done ?? this.done,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'subject': subject,
        'dueAt': dueAt.toIso8601String(),
        'priority': priority.name,
        'done': done,
        'durationMinutes': durationMinutes,
        'focusMinutes': focusMinutes,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    Priority priority = Priority.medium;
    final p = json['priority'];
    if (p is String) {
      for (final value in Priority.values) {
        if (value.name == p) priority = value;
      }
    }
    final completed = json['completedAt'];
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: (json['notes'] as String?) ?? '',
      subject: (json['subject'] as String?) ?? 'Other',
      dueAt: DateTime.parse(json['dueAt'] as String),
      priority: priority,
      done: (json['done'] as bool?) ?? false,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 60,
      focusMinutes: (json['focusMinutes'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
      completedAt: completed is String ? DateTime.tryParse(completed) : null,
    );
  }
}

/// One finished (or partly finished) focus session.
class FocusSession {
  const FocusSession({required this.at, required this.minutes});

  final DateTime at;
  final int minutes;

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'minutes': minutes,
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
        at: DateTime.parse(json['at'] as String),
        minutes: (json['minutes'] as num).toInt(),
      );
}
