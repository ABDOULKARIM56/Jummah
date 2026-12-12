import 'time_interval.dart';

/// Pure helpers for manipulating collections of [TimeInterval].
class IntervalMath {
  IntervalMath._();

  /// Sorts intervals by start time.
  static List<TimeInterval> sorted(List<TimeInterval> intervals) {
    final copy = List<TimeInterval>.from(intervals);
    copy.sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    return copy;
  }

  /// Merges overlapping or adjacent intervals.
  static List<TimeInterval> merge(List<TimeInterval> intervals) {
    if (intervals.isEmpty) return const [];
    final s = sorted(intervals);
    final result = <TimeInterval>[s.first];
    for (var i = 1; i < s.length; i++) {
      final last = result.last;
      final cur = s[i];
      if (cur.startSeconds <= last.endSeconds) {
        // merge
        final end = cur.endSeconds > last.endSeconds ? cur.endSeconds : last.endSeconds;
        result[result.length - 1] = TimeInterval(last.startSeconds, end);
      } else {
        result.add(cur);
      }
    }
    return result;
  }

  /// Total duration of the union of intervals.
  static int unionDuration(List<TimeInterval> intervals) {
    return merge(intervals).fold<int>(0, (sum, iv) => sum + iv.durationSeconds);
  }

  /// Subtracts [toRemove] from [source], returning the remaining portions.
  static List<TimeInterval> subtract(
      List<TimeInterval> source, List<TimeInterval> toRemove) {
    final mergedRemove = merge(toRemove);
    final result = <TimeInterval>[];
    for (final src in source) {
      var cursor = src.startSeconds;
      for (final r in mergedRemove) {
        if (r.endSeconds <= cursor) continue;
        if (r.startSeconds >= src.endSeconds) break;
        if (r.startSeconds > cursor) {
          result.add(TimeInterval(cursor, r.startSeconds.clamp(cursor, src.endSeconds)));
        }
        cursor = r.endSeconds > cursor ? r.endSeconds : cursor;
        if (cursor >= src.endSeconds) break;
      }
      if (cursor < src.endSeconds) {
        result.add(TimeInterval(cursor, src.endSeconds));
      }
    }
    return result.where((iv) => iv.durationSeconds > 0).toList();
  }

  /// Returns true if any two intervals overlap.
  static bool hasOverlap(List<TimeInterval> intervals) {
    final s = sorted(intervals);
    for (var i = 1; i < s.length; i++) {
      if (s[i].startSeconds < s[i - 1].endSeconds) return true;
    }
    return false;
  }

  /// Splits an interval into fixed-size chunks (last chunk may be smaller).
  static List<TimeInterval> split(TimeInterval interval, int chunkSeconds) {
    if (chunkSeconds <= 0) return [interval];
    final result = <TimeInterval>[];
    var cursor = interval.startSeconds;
    while (cursor < interval.endSeconds) {
      final end = (cursor + chunkSeconds) > interval.endSeconds
          ? interval.endSeconds
          : cursor + chunkSeconds;
      result.add(TimeInterval(cursor, end));
      cursor = end;
    }
    return result;
  }

  /// Selects intervals from [available] to fill up to [targetSeconds],
  /// using the provided [strategy].
  static List<TimeInterval> selectForQuota({
    required List<TimeInterval> available,
    required int targetSeconds,
    required SelectionStrategy strategy,
  }) {
    if (available.isEmpty || targetSeconds <= 0) return const [];
    final merged = merge(available);
    switch (strategy) {
      case SelectionStrategy.chronological:
        return _selectFirst(merged, targetSeconds);
      case SelectionStrategy.shortestFirst:
        final byLen = List<TimeInterval>.from(merged)
          ..sort((a, b) => a.durationSeconds.compareTo(b.durationSeconds));
        return _selectGreedy(byLen, targetSeconds);
      case SelectionStrategy.longestFirst:
        final byLen = List<TimeInterval>.from(merged)
          ..sort((a, b) => b.durationSeconds.compareTo(a.durationSeconds));
        return _selectGreedy(byLen, targetSeconds);
      case SelectionStrategy.balanced:
        // Prefer a mix: take from shortest then longest alternately.
        return _selectBalanced(merged, targetSeconds);
    }
  }

  static List<TimeInterval> _selectFirst(List<TimeInterval> ivs, int target) {
    final result = <TimeInterval>[];
    var acc = 0;
    for (final iv in ivs) {
      if (acc >= target) break;
      final remaining = target - acc;
      if (iv.durationSeconds <= remaining) {
        result.add(iv);
        acc += iv.durationSeconds;
      } else {
        result.add(TimeInterval(iv.startSeconds, iv.startSeconds + remaining));
        acc = target;
      }
    }
    return result;
  }

  static List<TimeInterval> _selectGreedy(List<TimeInterval> ivs, int target) {
    final result = <TimeInterval>[];
    var acc = 0;
    for (final iv in ivs) {
      if (acc >= target) break;
      final remaining = target - acc;
      if (iv.durationSeconds <= remaining) {
        result.add(iv);
        acc += iv.durationSeconds;
      } else {
        // partial from this interval
        result.add(TimeInterval(iv.startSeconds, iv.startSeconds + remaining));
        acc = target;
      }
    }
    return result;
  }

  static List<TimeInterval> _selectBalanced(List<TimeInterval> ivs, int target) {
    // Simple: sort by length ascending then pick first-fit.
    final byLen = List<TimeInterval>.from(ivs)
      ..sort((a, b) => a.durationSeconds.compareTo(b.durationSeconds));
    return _selectGreedy(byLen, target);
  }
}

enum SelectionStrategy { chronological, shortestFirst, longestFirst, balanced }
