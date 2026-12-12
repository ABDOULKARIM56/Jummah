import '../calculation/time_interval.dart';
import '../constants/time_constants.dart';

/// Parses a user input string for a given hour slot into a list of [TimeInterval].
/// Input examples: "7", "7,22", "0-7", "7-9,38-39", "0-35,50-60".
/// Boundaries are minutes within the hour; converted to seconds.
class IntervalParser {
  IntervalParser._();

  /// Returns parsed intervals in seconds (absolute within day) for the given [slotIndex] (0..23).
  /// Throws [FormatException] on invalid input.
  static List<TimeInterval> parse(String input, int slotIndex) {
    final baseSeconds = slotIndex * TimeConstants.secondsPerHour;
    final result = <TimeInterval>[];
    final trimmed = input.trim();
    if (trimmed.isEmpty) return result;

    final tokens = trimmed.split(',');
    for (final token in tokens) {
      final t = token.trim();
      if (t.isEmpty) continue;
      if (t.contains('-')) {
        final parts = t.split('-');
        if (parts.length != 2) throw FormatException('Intervalle invalide: $t');
        final a = int.tryParse(parts[0].trim());
        final b = int.tryParse(parts[1].trim());
        if (a == null || b == null) throw FormatException('Nombre invalide: $t');
        if (a < 0 || a > 60 || b < 0 || b > 60) {
          throw FormatException('Borne hors plage (0..60): $t');
        }
        if (b <= a) throw FormatException('Borne finale <= initiale: $t');
        result.add(TimeInterval(baseSeconds + a * 60, baseSeconds + b * 60));
      } else {
        final m = int.tryParse(t);
        if (m == null) throw FormatException('Minute invalide: $t');
        if (m < 0 || m > 59) throw FormatException('Minute hors plage (0..59): $t');
        result.add(TimeInterval(baseSeconds + m * 60, baseSeconds + (m + 1) * 60));
      }
    }

    // Detect overlaps
    final sorted = List<TimeInterval>.from(result)
      ..sort((a, b) => a.startSeconds.compareTo(b.startSeconds));
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].startSeconds < sorted[i - 1].endSeconds) {
        throw FormatException('Chevauchement détecté');
      }
    }
    return result;
  }
}
