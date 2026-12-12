import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../../domain/entities/global_objective.dart';

class ObjectiveRepository {
  final AppDatabase _db;
  ObjectiveRepository(this._db);

  Future<GlobalObjective?> get() async {
    final db = await _db.database;
    final rows = await db.query('global_objective', limit: 1);
    if (rows.isEmpty) return null;
    return GlobalObjective.fromMap(rows.first);
  }

  Future<void> save(GlobalObjective objective) async {
    final db = await _db.database;
    await db.insert(
      'global_objective',
      objective.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('global_objective', where: 'id = ?', whereArgs: [id]);
  }
}
