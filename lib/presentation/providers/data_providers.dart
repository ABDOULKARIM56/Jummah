import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/global_objective.dart';
import '../../domain/entities/weekly_plan.dart';
import '../../domain/entities/friday_session.dart';
import '../../domain/entities/initial_interval.dart';
import '../../domain/entities/completed_interval.dart';
import 'app_providers.dart';

final objectiveProvider = FutureProvider<GlobalObjective?>((ref) async {
  return ref.watch(objectiveRepositoryProvider).get();
});

final weeklyPlanProvider = FutureProvider<WeeklyPlan?>((ref) async {
  return ref.watch(weeklyPlanRepositoryProvider).getActive();
});

final intervalsProvider = FutureProvider<List<InitialInterval>>((ref) async {
  return ref.watch(intervalRepositoryProvider).getAll();
});

final fridaysProvider = FutureProvider<List<FridaySession>>((ref) async {
  return ref.watch(fridayRepositoryProvider).getAll();
});

final allCompletionsProvider = FutureProvider<List<CompletedInterval>>((ref) async {
  return ref.watch(completionRepositoryProvider).all();
});

final totalCompletedSecondsProvider = FutureProvider<int>((ref) async {
  return ref.watch(completionRepositoryProvider).totalCompletedSeconds();
});
