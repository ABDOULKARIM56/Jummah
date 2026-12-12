import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../providers/app_providers.dart';
import '../../core/calculation/interval_math.dart';
import '../../core/calculation/time_interval.dart';
import '../../core/calculation/calculation_engine.dart';
import '../../domain/entities/friday_session.dart';
import '../../domain/entities/weekly_plan.dart';
import '../../domain/entities/completed_interval.dart';

class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});

  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  DateTime? _date;
  FridaySession? _session;
  List<TimeInterval> _selected = [];
  bool _auto = true;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() => _date = picked);
    final repo = ref.read(fridayRepositoryProvider);
    var session = await repo.getByDate(picked);
    if (session == null) {
      session = FridaySession(date: picked);
      await repo.save(session);
    }
    setState(() => _session = session);
    await _compute();
  }

  Future<void> _compute() async {
    if (_session == null) return;
    final plan = await ref.read(weeklyPlanRepositoryProvider).getActive();
    final quota = plan?.weeklyQuotaSeconds ?? 7200;
    final strategy = plan?.selectionStrategy ?? SelectionStrategyEnum.chronological;
    final ivs = await ref.read(intervalRepositoryProvider).getAll();
    final completed = await ref.read(completionRepositoryProvider).forSession(_session!.id);
    final completedIvs = completed.map((c) => TimeInterval(c.startSeconds, c.endSeconds)).toList();
    final available = <TimeInterval>[];
    for (final init in ivs) {
      final rem = IntervalMath.subtract(
          [TimeInterval(init.startSeconds, init.endSeconds)], completedIvs);
      available.addAll(rem);
    }
    final sel = IntervalMath.selectForQuota(
      available: available,
      targetSeconds: quota,
      strategy: _mapStrategy(strategy),
    );
    setState(() => _selected = sel);
  }

  SelectionStrategy _mapStrategy(SelectionStrategyEnum e) {
    switch (e) {
      case SelectionStrategyEnum.chronological:
        return SelectionStrategy.chronological;
      case SelectionStrategyEnum.shortestFirst:
        return SelectionStrategy.shortestFirst;
      case SelectionStrategyEnum.longestFirst:
        return SelectionStrategy.longestFirst;
      case SelectionStrategyEnum.balanced:
        return SelectionStrategy.balanced;
    }
  }

  Future<void> _confirm() async {
    if (_session == null || _selected.isEmpty) return;
    final repo = ref.read(completionRepositoryProvider);
    for (final iv in _selected) {
      await repo.save(CompletedInterval(
        fridaySessionId: _session!.id,
        startSeconds: iv.startSeconds,
        endSeconds: iv.endSeconds,
      ));
    }
    final all = await repo.forSession(_session!.id);
    final total = all.fold<int>(0, (s, c) => s + c.durationSeconds);
    final updated = _session!.copyWith(completedSeconds: total, status: FridayStatus.inProgress);
    await ref.read(fridayRepositoryProvider).save(updated);
    setState(() => _session = updated);
    ref.invalidate(allCompletionsProvider);
    ref.invalidate(totalCompletedSecondsProvider);
    ref.invalidate(fridaysProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Planification confirmée')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Planification hebdomadaire')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: Text(_date == null ? 'Aucune date' : '${_date!.day}/${_date!.month}/${_date!.year}')),
              FilledButton(onPressed: _pickDate, child: const Text('Vendredi')),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Mode automatique'),
            value: _auto,
            onChanged: (v) => setState(() => _auto = v),
          ),
          const SizedBox(height: 8),
          if (_selected.isNotEmpty) ...[
            const Text('Sélection proposée:', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._selected.map((iv) => ListTile(
                  title: Text('${iv.startSeconds ~/ 3600}h${(iv.startSeconds % 3600) ~/ 60} - '
                      '${iv.endSeconds ~/ 3600}h${(iv.endSeconds % 3600) ~/ 60}'),
                  subtitle: Text(CalculationEngine.formatHms(iv.durationSeconds)),
                )),
            const SizedBox(height: 8),
            FilledButton(onPressed: _confirm, child: const Text('Confirmer la planification')),
          ],
        ],
      ),
    );
  }
}
