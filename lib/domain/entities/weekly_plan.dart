import 'package:uuid/uuid.dart';

enum DistributionMode { automatic, manual }

enum SelectionStrategyEnum { chronological, shortestFirst, longestFirst, balanced }

class WeeklyPlan {
  final String id;
  final int weeklyQuotaSeconds;
  final DateTime startDate;
  final DistributionMode distributionMode;
  final SelectionStrategyEnum selectionStrategy;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklyPlan({
    String? id,
    required this.weeklyQuotaSeconds,
    required this.startDate,
    this.distributionMode = DistributionMode.manual,
    this.selectionStrategy = SelectionStrategyEnum.chronological,
    this.active = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  WeeklyPlan copyWith({
    String? id,
    int? weeklyQuotaSeconds,
    DateTime? startDate,
    DistributionMode? distributionMode,
    SelectionStrategyEnum? selectionStrategy,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeeklyPlan(
      id: id ?? this.id,
      weeklyQuotaSeconds: weeklyQuotaSeconds ?? this.weeklyQuotaSeconds,
      startDate: startDate ?? this.startDate,
      distributionMode: distributionMode ?? this.distributionMode,
      selectionStrategy: selectionStrategy ?? this.selectionStrategy,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'weekly_quota_seconds': weeklyQuotaSeconds,
        'start_date': startDate.toIso8601String(),
        'distribution_mode': distributionMode.name,
        'selection_strategy': selectionStrategy.name,
        'active': active ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory WeeklyPlan.fromMap(Map<String, dynamic> m) => WeeklyPlan(
        id: m['id'] as String,
        weeklyQuotaSeconds: m['weekly_quota_seconds'] as int,
        startDate: DateTime.parse(m['start_date'] as String),
        distributionMode: DistributionMode.values
            .firstWhere((e) => e.name == m['distribution_mode']),
        selectionStrategy: SelectionStrategyEnum.values
            .firstWhere((e) => e.name == m['selection_strategy']),
        active: (m['active'] as int) == 1,
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );
}
