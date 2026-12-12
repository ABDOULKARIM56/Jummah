import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/objective_repository.dart';
import '../../data/repositories/weekly_plan_repository.dart';
import '../../data/repositories/friday_repository.dart';
import '../../data/repositories/interval_repository.dart';
import '../../data/repositories/completion_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final objectiveRepositoryProvider =
    Provider<ObjectiveRepository>((ref) => ObjectiveRepository(ref.watch(appDatabaseProvider)));

final weeklyPlanRepositoryProvider =
    Provider<WeeklyPlanRepository>((ref) => WeeklyPlanRepository(ref.watch(appDatabaseProvider)));

final fridayRepositoryProvider =
    Provider<FridayRepository>((ref) => FridayRepository(ref.watch(appDatabaseProvider)));

final intervalRepositoryProvider =
    Provider<IntervalRepository>((ref) => IntervalRepository(ref.watch(appDatabaseProvider)));

final completionRepositoryProvider =
    Provider<CompletionRepository>((ref) => CompletionRepository(ref.watch(appDatabaseProvider)));
