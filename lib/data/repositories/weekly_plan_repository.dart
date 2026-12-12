import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../../domain/entities/weekly_plan.dart';

class WeeklyPlanRepository {
  final AppDatabase _db;
  WeeklyPlanRepository(this._db);

  Future<WeeklyPlan?> getActive() async {
    final db = await _db.database;
    final rows = await db.query('weekly_plan',
        where: 'active = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return null;
    return WeeklyPlan.fromMap(rows.first);
  }

  Future<List<WeeklyPlan>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('weekly_plan', orderBy: 'start_date DESC');
    return rows.map(WeeklyPlan.fromMap).toList();
  }

  Future<void> save(WeeklyPlan plan) async {
    final db = await _db.database;
    await db.insert('weekly_plan', plan.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('weekly_plan', where: 'id = ?', whereArgs: [id]);
  }
}
