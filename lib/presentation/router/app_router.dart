import 'package:go_router/go_router.dart';
import '../screens/dashboard_screen.dart';
import '../screens/objective_screen.dart';
import '../screens/hours_screen.dart';
import '../screens/intervals_screen.dart';
import '../screens/availability_screen.dart';
import '../screens/realization_screen.dart';
import '../screens/planning_screen.dart';
import '../screens/fridays_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
    GoRoute(path: '/objective', builder: (_, _) => const ObjectiveScreen()),
    GoRoute(path: '/hours', builder: (_, _) => const HoursScreen()),
    GoRoute(path: '/intervals', builder: (_, _) => const IntervalsScreen()),
    GoRoute(path: '/availability', builder: (_, _) => const AvailabilityScreen()),
    GoRoute(path: '/realization', builder: (_, _) => const RealizationScreen()),
    GoRoute(path: '/planning', builder: (_, _) => const PlanningScreen()),
    GoRoute(path: '/fridays', builder: (_, _) => const FridaysScreen()),
    GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  ],
);
