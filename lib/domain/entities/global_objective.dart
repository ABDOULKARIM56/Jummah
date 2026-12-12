import 'package:uuid/uuid.dart';

class GlobalObjective {
  final String id;
  final int targetSeconds;
  final DateTime createdAt;
  final DateTime updatedAt;

  GlobalObjective({
    String? id,
    required this.targetSeconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  GlobalObjective copyWith({
    String? id,
    int? targetSeconds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GlobalObjective(
      id: id ?? this.id,
      targetSeconds: targetSeconds ?? this.targetSeconds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'target_seconds': targetSeconds,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory GlobalObjective.fromMap(Map<String, dynamic> m) => GlobalObjective(
        id: m['id'] as String,
        targetSeconds: m['target_seconds'] as int,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
