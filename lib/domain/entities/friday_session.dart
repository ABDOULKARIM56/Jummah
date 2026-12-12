import 'package:uuid/uuid.dart';

enum FridayStatus { notStarted, inProgress, quotaReached, quotaPartial, closed }

class FridaySession {
  final String id;
  final DateTime date;
  final FridayStatus status;
  final int plannedSeconds;
  final int completedSeconds;
  final DateTime createdAt;
  final DateTime updatedAt;

  FridaySession({
    String? id,
    required this.date,
    this.status = FridayStatus.notStarted,
    this.plannedSeconds = 0,
    this.completedSeconds = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  FridaySession copyWith({
    String? id,
    DateTime? date,
    FridayStatus? status,
    int? plannedSeconds,
    int? completedSeconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FridaySession(
      id: id ?? this.id,
      date: date ?? this.date,
      status: status ?? this.status,
      plannedSeconds: plannedSeconds ?? this.plannedSeconds,
      completedSeconds: completedSeconds ?? this.completedSeconds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'status': status.name,
        'planned_seconds': plannedSeconds,
        'completed_seconds': completedSeconds,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory FridaySession.fromMap(Map<String, dynamic> m) => FridaySession(
        id: m['id'] as String,
        date: DateTime.parse(m['date'] as String),
        status: FridayStatus.values.firstWhere((e) => e.name == m['status']),
        plannedSeconds: m['planned_seconds'] as int,
        completedSeconds: m['completed_seconds'] as int,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
