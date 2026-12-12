import 'package:flutter_test/flutter_test.dart';
import 'package:jummah/core/calculation/calculation_engine.dart';
import 'package:jummah/core/constants/time_constants.dart';

void main() {
  group('CalculationEngine', () {
    test('theoreticalWeeks', () {
      expect(CalculationEngine.theoreticalWeeks(86400, 7200), 12);
      expect(CalculationEngine.theoreticalWeeks(86400, 18000), 5);
    });
    test('remainingObjective', () {
      expect(CalculationEngine.remainingObjective(86400, 30600), 55800);
      expect(CalculationEngine.remainingObjective(86400, 100000), 0);
    });
    test('progressPercent capped', () {
      expect(CalculationEngine.progressPercent(86400, 43200), 50.0);
      expect(CalculationEngine.progressPercent(86400, 100000), 100.0);
    });
    test('formatHms', () {
      expect(CalculationEngine.formatHms(3661), '01:01:01');
      expect(CalculationEngine.formatHms(0), '00:00:00');
    });
    test('toSeconds/fromSeconds', () {
      expect(CalculationEngine.toSeconds(1, 30), 5400);
      final r = CalculationEngine.fromSeconds(5400);
      expect(r.hours, 1);
      expect(r.minutes, 30);
      expect(r.seconds, 0);
    });
    test('default objective', () {
      expect(TimeConstants.defaultObjectiveSeconds, 86400);
    });
  });
}
