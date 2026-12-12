import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../providers/app_providers.dart';
import '../../core/calculation/interval_math.dart';
import '../../core/calculation/time_interval.dart';
import '../../core/calculation/calculation_engine.dart';
import '../../domain/entities/friday_session.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  DateTime? _date;
  FridaySession? _session;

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

  @override
  Widget build(BuildContext context) {
    final intervalsAsync = ref.watch(intervalsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Disponibilités')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(_date == null
                      ? 'Aucune date sélectionnée'
                      : 'Vendredi: ${_date!.day}/${_date!.month}/${_date!.year}'),
                ),
                FilledButton(onPressed: _pickDate, child: const Text('Choisir vendredi')),
              ],
            ),
          ),
          Expanded(
            child: intervalsAsync.when(
              data: (ivs) {
                if (_session == null) {
                  return const Center(child: Text('Choisissez un vendredi.'));
                }
                return FutureBuilder(
                  future: ref.read(completionRepositoryProvider).forSession(_session!.id),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final completed = snap.data!;
                    final completedIntervals = completed
                        .map((c) => TimeInterval(c.startSeconds, c.endSeconds))
                        .toList();
                    // group initial intervals
                    final availableList = <Widget>[];
                    for (final init in ivs) {
                      final initIv = TimeInterval(init.startSeconds, init.endSeconds);
                      final remaining = IntervalMath.subtract([initIv], completedIntervals);
                      final remainingDur = remaining.fold<int>(0, (s, i) => s + i.durationSeconds);
                      final realized = initIv.durationSeconds - remainingDur;
                      final state = remaining.isEmpty
                          ? 'Terminé'
                          : (realized > 0 ? 'Partiel' : 'Disponible');
                      availableList.add(Card(
                        child: ListTile(
                          title: Text('${init.startSeconds ~/ 3600}h '
                              '${_fmt(init.startSeconds % 3600)} - ${_fmt(init.endSeconds % 3600)}'),
                          subtitle: Text(
                              'Initial: ${CalculationEngine.formatHms(init.durationSeconds)} | '
                              'Réalisé: ${CalculationEngine.formatHms(realized)} | '
                              'Dispo: ${CalculationEngine.formatHms(remaining.fold<int>(0, (s, i) => s + i.durationSeconds))} | $state'),
                        ),
                      ));
                      for (final r in remaining) {
                        availableList.add(Padding(
                          padding: const EdgeInsets.only(left: 32),
                          child: Text(
                            'Disponible: ${_fmt(r.startSeconds % 3600 == 0 ? r.startSeconds : r.startSeconds)} '
                            '${CalculationEngine.formatHms(r.durationSeconds)}',
                            style: const TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ));
                      }
                    }
                    return ListView(padding: const EdgeInsets.all(16), children: availableList);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erreur: $e')),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
