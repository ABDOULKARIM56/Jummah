import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../../core/calculation/calculation_engine.dart';

class IntervalsScreen extends ConsumerWidget {
  const IntervalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(intervalsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Intervalles spécifiques')),
      body: async.when(
        data: (ivs) {
          if (ivs.isEmpty) {
            return const Center(child: Text('Aucun intervalle défini. Utilisez "24 heures".'));
          }
          return ListView.builder(
            itemCount: ivs.length,
            itemBuilder: (context, i) {
              final iv = ivs[i];
              final hour = iv.slotIndex;
              final start = iv.startSeconds % 3600;
              final end = iv.endSeconds % 3600;
              return ListTile(
                title: Text('${hour.toString().padLeft(2, '0')}h '
                    '${_fmt(start)} - ${_fmt(end)}'),
                subtitle: Text(CalculationEngine.formatHms(iv.durationSeconds)),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
