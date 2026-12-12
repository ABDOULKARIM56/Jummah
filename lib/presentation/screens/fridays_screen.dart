import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../../core/calculation/calculation_engine.dart';

class FridaysScreen extends ConsumerWidget {
  const FridaysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(fridaysProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des vendredis')),
      body: async.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('Aucune session.'));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final f = list[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  title: Text('${f.date.day}/${f.date.month}/${f.date.year}'),
                  subtitle: Text(
                      'Prévu: ${CalculationEngine.formatHms(f.plannedSeconds)} | '
                      'Réalisé: ${CalculationEngine.formatHms(f.completedSeconds)} | ${f.status.name}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
