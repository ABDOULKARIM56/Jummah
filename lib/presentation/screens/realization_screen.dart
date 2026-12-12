import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../providers/app_providers.dart';
import '../../domain/entities/friday_session.dart';
import '../../domain/entities/completed_interval.dart';
import '../../core/calculation/time_interval.dart';
import '../../core/calculation/interval_math.dart';

class RealizationScreen extends ConsumerStatefulWidget {
  const RealizationScreen({super.key});

  @override
  ConsumerState<RealizationScreen> createState() => _RealizationScreenState();
}

class _RealizationScreenState extends ConsumerState<RealizationScreen> {
  DateTime? _date;
  FridaySession? _session;
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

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
    ref.invalidate(fridaysProvider);
  }

  int _parseTime(String s) {
    final parts = s.split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    return h * 3600 + m * 60;
  }

  Future<void> _save() async {
    if (_session == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez un vendredi')));
      return;
    }
    int start, end;
    try {
      start = _parseTime(_startCtrl.text.trim());
      end = _parseTime(_endCtrl.text.trim());
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Format HH:MM invalide')));
      return;
    }
    if (end <= start) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fin <= début')));
      return;
    }
    final repo = ref.read(completionRepositoryProvider);
    final existing = await repo.forSession(_session!.id);
    final newIv = TimeInterval(start, end);
    // check overlap with existing
    final existingIvs = existing.map((c) => TimeInterval(c.startSeconds, c.endSeconds)).toList();
    if (IntervalMath.hasOverlap([...existingIvs, newIv])) {
      for (final e in existingIvs) {
        if (e.overlaps(newIv)) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chevauchement avec une réalisation existante')));
          return;
        }
      }
    }

    final completed = CompletedInterval(
      fridaySessionId: _session!.id,
      startSeconds: start,
      endSeconds: end,
    );
    await repo.save(completed);

    // update session completed seconds
    final all = await repo.forSession(_session!.id);
    final total = all.fold<int>(0, (s, c) => s + c.durationSeconds);
    final updated = _session!.copyWith(completedSeconds: total, status: FridayStatus.inProgress);
    await ref.read(fridayRepositoryProvider).save(updated);
    setState(() => _session = updated);

    ref.invalidate(allCompletionsProvider);
    ref.invalidate(totalCompletedSecondsProvider);
    ref.invalidate(fridaysProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Réalisation enregistrée')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enregistrement de réalisation')),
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
          TextField(controller: _startCtrl, decoration: const InputDecoration(labelText: 'Début (HH:MM)')),
          const SizedBox(height: 8),
          TextField(controller: _endCtrl, decoration: const InputDecoration(labelText: 'Fin (HH:MM)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Enregistrer')),
        ],
      ),
    );
  }
}
