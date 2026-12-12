import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/data_providers.dart';
import '../../core/calculation/calculation_engine.dart';
import '../../core/constants/time_constants.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final objectiveAsync = ref.watch(objectiveProvider);
    final planAsync = ref.watch(weeklyPlanProvider);
    final totalAsync = ref.watch(totalCompletedSecondsProvider);
    final intervalsAsync = ref.watch(intervalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      drawer: _drawer(context),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(objectiveProvider);
          ref.invalidate(weeklyPlanProvider);
          ref.invalidate(totalCompletedSecondsProvider);
          ref.invalidate(intervalsProvider);
          ref.invalidate(fridaysProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            objectiveAsync.when(
              data: (obj) {
                final target = obj?.targetSeconds ?? TimeConstants.defaultObjectiveSeconds;
                final completed = totalAsync.value ?? 0;
                final remaining = CalculationEngine.remainingObjective(target, completed);
                final percent = CalculationEngine.progressPercent(target, completed);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _card('Objectif global', [
                      _row('Objectif', CalculationEngine.formatHms(target)),
                      _row('Réalisé', CalculationEngine.formatHms(completed)),
                      _row('Restant', CalculationEngine.formatHms(remaining)),
                      _row('Progression', '${percent.toStringAsFixed(1)} %'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: percent / 100),
                    ]),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Erreur: $e'),
            ),
            const SizedBox(height: 12),
            planAsync.when(
              data: (plan) {
                if (plan == null) {
                  return _card('Quota hebdomadaire', [
                    const Text('Aucun quota défini.'),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => context.go('/settings'),
                      child: const Text('Configurer'),
                    ),
                  ]);
                }
                final weeks = CalculationEngine.theoreticalWeeks(
                    (objectiveAsync.value?.targetSeconds ?? TimeConstants.defaultObjectiveSeconds),
                    plan.weeklyQuotaSeconds);
                return _card('Quota hebdomadaire', [
                  _row('Quota', CalculationEngine.formatHms(plan.weeklyQuotaSeconds)),
                  _row('Vendredis théoriques', '$weeks'),
                  _row('Mode', plan.distributionMode.name),
                ]);
              },
              loading: () => const SizedBox.shrink(),
              error: (e, _) => Text('Erreur: $e'),
            ),
            const SizedBox(height: 12),
            intervalsAsync.when(
              data: (ivs) {
                final total = ivs.fold<int>(0, (s, i) => s + i.durationSeconds);
                return _card('Intervalles spécifiques', [
                  _row('Nombre', '${ivs.length}'),
                  _row('Durée totale', CalculationEngine.formatHms(total)),
                ]);
              },
              loading: () => const SizedBox.shrink(),
              error: (e, _) => Text('Erreur: $e'),
            ),
            const SizedBox(height: 12),
            _card('Actions rapides', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(label: const Text('Objectif'), onPressed: () => context.go('/objective')),
                  ActionChip(label: const Text('24 heures'), onPressed: () => context.go('/hours')),
                  ActionChip(label: const Text('Intervalles'), onPressed: () => context.go('/intervals')),
                  ActionChip(label: const Text('Disponibilités'), onPressed: () => context.go('/availability')),
                  ActionChip(label: const Text('Réalisation'), onPressed: () => context.go('/realization')),
                  ActionChip(label: const Text('Planification'), onPressed: () => context.go('/planning')),
                  ActionChip(label: const Text('Vendredis'), onPressed: () => context.go('/fridays')),
                  ActionChip(label: const Text('Statistiques'), onPressed: () => context.go('/stats')),
                  ActionChip(label: const Text('Paramètres'), onPressed: () => context.go('/settings')),
                ],
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _drawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(child: Text('Jummah', style: TextStyle(fontSize: 24))),
          ListTile(title: const Text('Tableau de bord'), onTap: () { Navigator.pop(context); context.go('/'); }),
          ListTile(title: const Text('Objectif'), onTap: () { Navigator.pop(context); context.go('/objective'); }),
          ListTile(title: const Text('24 heures'), onTap: () { Navigator.pop(context); context.go('/hours'); }),
          ListTile(title: const Text('Intervalles'), onTap: () { Navigator.pop(context); context.go('/intervals'); }),
          ListTile(title: const Text('Disponibilités'), onTap: () { Navigator.pop(context); context.go('/availability'); }),
          ListTile(title: const Text('Réalisation'), onTap: () { Navigator.pop(context); context.go('/realization'); }),
          ListTile(title: const Text('Planification'), onTap: () { Navigator.pop(context); context.go('/planning'); }),
          ListTile(title: const Text('Vendredis'), onTap: () { Navigator.pop(context); context.go('/fridays'); }),
          ListTile(title: const Text('Statistiques'), onTap: () { Navigator.pop(context); context.go('/stats'); }),
          ListTile(title: const Text('Paramètres'), onTap: () { Navigator.pop(context); context.go('/settings'); }),
        ],
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))],
      ),
    );
  }
}
