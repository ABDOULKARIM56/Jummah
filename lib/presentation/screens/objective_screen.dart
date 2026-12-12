import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/data_providers.dart';
import '../providers/app_providers.dart';
import '../../domain/entities/global_objective.dart';
import '../../domain/entities/weekly_plan.dart';
import '../../core/calculation/calculation_engine.dart';

class ObjectiveScreen extends ConsumerStatefulWidget {
  const ObjectiveScreen({super.key});

  @override
  ConsumerState<ObjectiveScreen> createState() => _ObjectiveScreenState();
}

class _ObjectiveScreenState extends ConsumerState<ObjectiveScreen> {
  final _hoursCtrl = TextEditingController(text: '24');
  final _minutesCtrl = TextEditingController(text: '0');
  final _quotaHoursCtrl = TextEditingController(text: '2');
  final _quotaMinutesCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _hoursCtrl.dispose();
    _minutesCtrl.dispose();
    _quotaHoursCtrl.dispose();
    _quotaMinutesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final h = int.tryParse(_hoursCtrl.text) ?? 24;
    final m = int.tryParse(_minutesCtrl.text) ?? 0;
    final target = CalculationEngine.toSeconds(h, m);
    final qh = int.tryParse(_quotaHoursCtrl.text) ?? 2;
    final qm = int.tryParse(_quotaMinutesCtrl.text) ?? 0;
    final quota = CalculationEngine.toSeconds(qh, qm);

    final objRepo = ref.read(objectiveRepositoryProvider);
    final planRepo = ref.read(weeklyPlanRepositoryProvider);

    final existingObj = await objRepo.get();
    final obj = (existingObj ?? GlobalObjective(targetSeconds: target))
        .copyWith(targetSeconds: target);
    await objRepo.save(obj);

    final existingPlan = await planRepo.getActive();
    final plan = (existingPlan ??
            WeeklyPlan(weeklyQuotaSeconds: quota, startDate: DateTime.now()))
        .copyWith(weeklyQuotaSeconds: quota);
    await planRepo.save(plan);

    ref.invalidate(objectiveProvider);
    ref.invalidate(weeklyPlanProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enregistré')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Objectif & quota')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Objectif global', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _hoursCtrl, decoration: const InputDecoration(labelText: 'Heures'), keyboardType: TextInputType.number)),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _minutesCtrl, decoration: const InputDecoration(labelText: 'Minutes'), keyboardType: TextInputType.number)),
                    ],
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
                  const Text('Quota hebdomadaire (vendredi)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _quotaHoursCtrl, decoration: const InputDecoration(labelText: 'Heures'), keyboardType: TextInputType.number)),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _quotaMinutesCtrl, decoration: const InputDecoration(labelText: 'Minutes'), keyboardType: TextInputType.number)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Enregistrer')),
        ],
      ),
    );
  }
}
