import '../constants/time_constants.dart';

/// Pure calculation engine. All methods are deterministic and side-effect free.
class CalculationEngine {
  CalculationEngine._();

  /// Theoretical number of Fridays needed to reach [objectiveSeconds]
  /// with a weekly quota of [weeklyQuotaSeconds].
  static int theoreticalWeeks(int objectiveSeconds, int weeklyQuotaSeconds) {
    if (weeklyQuotaSeconds <= 0) return 0;
    return (objectiveSeconds + weeklyQuotaSeconds - 1) ~/ weeklyQuotaSeconds;
  }

  /// Remaining seconds for the global objective.
  static int remainingObjective(int objectiveSeconds, int completedSeconds) {
    final r = objectiveSeconds - completedSeconds;
    return r < 0 ? 0 : r;
  }

  /// Progress percentage (0..100), capped at 100.
  static double progressPercent(int objectiveSeconds, int completedSeconds) {
    if (objectiveSeconds <= 0) return 0;
    final p = (completedSeconds / objectiveSeconds) * 100;
    if (p < 0) return 0;
    if (p > 100) return 100;
    return p;
  }

  /// Overflow beyond objective (if completed exceeds objective).
  static int overflowSeconds(int objectiveSeconds, int completedSeconds) {
    final o = completedSeconds - objectiveSeconds;
    return o < 0 ? 0 : o;
  }

  /// Last Friday receives only the remainder.
  /// Returns the quota for a given week index (0-based) among [weeks] weeks.
  static int quotaForWeek(int weekIndex, int weeks, int objectiveSeconds,
      int weeklyQuotaSeconds) {
    if (weekIndex < 0 || weekIndex >= weeks) return 0;
    final consumed = weekIndex * weeklyQuotaSeconds;
    final remaining = objectiveSeconds - consumed;
    if (remaining <= 0) return 0;
    return remaining < weeklyQuotaSeconds ? remaining : weeklyQuotaSeconds;
  }

  /// Formats seconds as HH:MM:SS.
  static String formatHms(int totalSeconds) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${sec.toString().padLeft(2, '0')}';
  }

  /// Formats seconds as a human readable string (Xh Ym Zs), omitting zeros.
  static String formatHuman(int totalSeconds) {
    final s = totalSeconds < 0 ? 0 : totalSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    final parts = <String>[];
    if (h > 0) parts.add('${h}h');
    if (m > 0) parts.add('${m}m');
    if (sec > 0 || parts.isEmpty) parts.add('${sec}s');
    return parts.join(' ');
  }

  /// Converts (hours, minutes, seconds) to total seconds.
  static int toSeconds(int hours, int minutes, [int seconds = 0]) {
    return hours * TimeConstants.secondsPerHour +
        minutes * TimeConstants.secondsPerMinute +
        seconds;
  }

  /// Splits total seconds into (hours, minutes, seconds).
  static ({int hours, int minutes, int seconds}) fromSeconds(int total) {
    final s = total < 0 ? 0 : total;
    return (
      hours: s ~/ 3600,
      minutes: (s % 3600) ~/ 60,
      seconds: s % 60,
    );
  }
}
