import 'package:flutter_test/flutter_test.dart';
import 'package:jummah/core/calculation/interval_math.dart';
import 'package:jummah/core/calculation/time_interval.dart';

void main() {
  group('IntervalMath', () {
    test('merge adjacent/overlap', () {
      final ivs = [TimeInterval(0, 60), TimeInterval(60, 120)];
      final m = IntervalMath.merge(ivs);
      expect(m.length, 1);
      expect(m.first.durationSeconds, 120);
    });
    test('subtract', () {
      final src = [TimeInterval(0, 3600)];
      final rem = [TimeInterval(0, 1200)];
      final r = IntervalMath.subtract(src, rem);
      expect(r.length, 1);
      expect(r.first.startSeconds, 1200);
      expect(r.first.endSeconds, 3600);
    });
    test('unionDuration', () {
      final ivs = [TimeInterval(0, 100), TimeInterval(50, 150)];
      expect(IntervalMath.unionDuration(ivs), 150);
    });
    test('hasOverlap', () {
      expect(IntervalMath.hasOverlap([TimeInterval(0, 100), TimeInterval(50, 150)]), true);
      expect(IntervalMath.hasOverlap([TimeInterval(0, 100), TimeInterval(100, 200)]), false);
    });
    test('selectForQuota chronological', () {
      final avail = [TimeInterval(0, 2400), TimeInterval(3600, 6600)];
      final sel = IntervalMath.selectForQuota(
        available: avail,
        targetSeconds: 3000,
        strategy: SelectionStrategy.chronological,
      );
      final total = sel.fold<int>(0, (s, i) => s + i.durationSeconds);
      expect(total, 3000);
    });
  });
}
