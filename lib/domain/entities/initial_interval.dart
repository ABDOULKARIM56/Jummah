import 'package:uuid/uuid.dart';

/// A specific interval defined within a 24-hour day (template, reusable).
class InitialInterval {
  final String id;
  final int slotIndex; // 0..23 hour index
  final int startSeconds; // within day
  final int endSeconds; // within day, exclusive
  final int durationSeconds;
  final DateTime createdAt;
  final DateTime updatedAt;

  InitialInterval({
    String? id,
    required this.slotIndex,
    required this.startSeconds,
    required this.endSeconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        durationSeconds = endSeconds - startSeconds,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  InitialInterval copyWith({
    String? id,
    int? slotIndex,
    int? startSeconds,
    int? endSeconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final s = startSeconds ?? this.startSeconds;
    final e = endSeconds ?? this.endSeconds;
    return InitialInterval(
      id: id ?? this.id,
      slotIndex: slotIndex ?? this.slotIndex,
      startSeconds: s,
      endSeconds: e,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'slot_index': slotIndex,
        'start_seconds': startSeconds,
        'end_seconds': endSeconds,
        'duration_seconds': durationSeconds,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory InitialInterval.fromMap(Map<String, dynamic> m) => InitialInterval(
        id: m['id'] as String,
        slotIndex: m['slot_index'] as int,
        startSeconds: m['start_seconds'] as int,
        endSeconds: m['end_seconds'] as int,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
