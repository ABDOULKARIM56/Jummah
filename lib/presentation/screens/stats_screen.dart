import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../../core/calculation/calculation_engine.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalAsync = ref.watch(totalCompletedSecondsProvider);
    final fridaysAsync = ref.watch(fridaysProvider);
    final intervalsAsync = ref.watch(intervalsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Global', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  totalAsync.when(
                    data: (t) => Text('Temps réalisé: ${CalculationEngine.formatHms(t)}'),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text('Erreur: $e'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Vendredis', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  fridaysAsync.when(
                    data: (list) => Text('Nombre de sessions: ${list.length}'),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text('Erreur: $e'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Intervalles', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  intervalsAsync.when(
                    data: (ivs) => Text('Nombre: ${ivs.length}'),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text('Erreur: $e'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
