import '../constants/time_constants.dart';

/// Immutable value object representing a time interval within a single day.
/// Boundaries are expressed in seconds from 00:00:00 (0 .. 86400).
/// The end boundary is exclusive.
class TimeInterval {
  final int startSeconds;
  final int endSeconds;

  const TimeInterval(this.startSeconds, this.endSeconds)
      : assert(startSeconds >= 0),
        assert(endSeconds <= TimeConstants.secondsPerDay),
        assert(startSeconds < endSeconds);

  int get durationSeconds => endSeconds - startSeconds;

  bool get isEmpty => durationSeconds <= 0;

  bool contains(int second) => second >= startSeconds && second < endSeconds;

  bool overlaps(TimeInterval other) =>
      startSeconds < other.endSeconds && other.startSeconds < endSeconds;

  TimeInterval? intersection(TimeInterval other) {
    final s = startSeconds > other.startSeconds ? startSeconds : other.startSeconds;
    final e = endSeconds < other.endSeconds ? endSeconds : other.endSeconds;
    if (s >= e) return null;
    return TimeInterval(s, e);
  }

  @override
  bool operator ==(Object other) =>
      other is TimeInterval &&
      other.startSeconds == startSeconds &&
      other.endSeconds == endSeconds;

  @override
  int get hashCode => Object.hash(startSeconds, endSeconds);

  @override
  String toString() => 'TimeInterval($startSeconds, $endSeconds)';
}
