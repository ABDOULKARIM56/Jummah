/// Time constants used throughout the application.
/// All calculations are performed in integer seconds to avoid rounding errors.
class TimeConstants {
  TimeConstants._();

  static const int secondsPerMinute = 60;
  static const int secondsPerHour = 3600;
  static const int secondsPerDay = 86400;
  static const int minutesPerHour = 60;
  static const int hoursPerDay = 24;
  static const int minutesPerDay = 1440;

  /// Default global objective: 24 hours.
  static const int defaultObjectiveSeconds = secondsPerDay;
}
