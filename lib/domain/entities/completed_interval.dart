import 'package:uuid/uuid.dart';

class CompletedInterval {
  final String id;
  final String fridaySessionId;
  final String? initialIntervalId;
  final int startSeconds;
  final int endSeconds;
  final int durationSeconds;
  final String status; // completed/partial
  final DateTime createdAt;
  final DateTime updatedAt;

  CompletedInterval({
    String? id,
    required this.fridaySessionId,
    this.initialIntervalId,
    required this.startSeconds,
    required this.endSeconds,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        durationSeconds = endSeconds - startSeconds,
        status = status ?? 'completed',
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  CompletedInterval copyWith({
    String? id,
    String? fridaySessionId,
    String? initialIntervalId,
    int? startSeconds,
    int? endSeconds,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final s = startSeconds ?? this.startSeconds;
    final e = endSeconds ?? this.endSeconds;
    return CompletedInterval(
      id: id ?? this.id,
      fridaySessionId: fridaySessionId ?? this.fridaySessionId,
      initialIntervalId: initialIntervalId ?? this.initialIntervalId,
      startSeconds: s,
      endSeconds: e,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'friday_session_id': fridaySessionId,
        'initial_interval_id': initialIntervalId,
        'start_seconds': startSeconds,
        'end_seconds': endSeconds,
        'duration_seconds': durationSeconds,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory CompletedInterval.fromMap(Map<String, dynamic> m) => CompletedInterval(
        id: m['id'] as String,
        fridaySessionId: m['friday_session_id'] as String,
        initialIntervalId: m['initial_interval_id'] as String?,
        startSeconds: m['start_seconds'] as int,
        endSeconds: m['end_seconds'] as int,
        status: m['status'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
