import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../providers/app_providers.dart';
import '../../core/utils/interval_parser.dart';
import '../../domain/entities/initial_interval.dart';

class HoursScreen extends ConsumerStatefulWidget {
  const HoursScreen({super.key});

  @override
  ConsumerState<HoursScreen> createState() => _HoursScreenState();
}

class _HoursScreenState extends ConsumerState<HoursScreen> {
  final List<TextEditingController> _controllers =
      List.generate(24, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final ivs = await ref.read(intervalRepositoryProvider).getAll();
    // group by slot
    final bySlot = <int, List<String>>{};
    for (final iv in ivs) {
      bySlot.putIfAbsent(iv.slotIndex, () => []);
      final startMin = (iv.startSeconds % 3600) ~/ 60;
      final endMin = (iv.endSeconds % 3600) ~/ 60;
      final isSingleMinute = (iv.endSeconds - iv.startSeconds) == 60 &&
          (iv.startSeconds % 60 == 0);
      if (isSingleMinute) {
        bySlot[iv.slotIndex]!.add('$startMin');
      } else {
        bySlot[iv.slotIndex]!.add('$startMin-$endMin');
      }
    }
    for (var i = 0; i < 24; i++) {
      final parts = bySlot[i];
      if (parts != null && parts.isNotEmpty) {
        _controllers[i].text = parts.join(',');
      }
    }
  }

  Future<void> _save() async {
    final all = <InitialInterval>[];
    for (var i = 0; i < 24; i++) {
      final text = _controllers[i].text.trim();
      if (text.isEmpty) continue;
      try {
        final parsed = IntervalParser.parse(text, i);
        for (final iv in parsed) {
          all.add(InitialInterval(
            slotIndex: i,
            startSeconds: iv.startSeconds,
            endSeconds: iv.endSeconds,
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur tranche ${i}h: $e')),
          );
        }
        return;
      }
    }
    await ref.read(intervalRepositoryProvider).replaceAll(all);
    ref.invalidate(intervalsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Intervalles enregistrés')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des 24 heures')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: 24,
              itemBuilder: (context, i) {
                final label =
                    '${i.toString().padLeft(2, '0')}h-${((i + 1) % 24).toString().padLeft(2, '0')}h';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(width: 90, child: Text(label)),
                      Expanded(
                        child: TextField(
                          controller: _controllers[i],
                          decoration: const InputDecoration(
                            hintText: 'ex: 7,22 ou 0-7',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ),
        ],
      ),
    );
  }
}
