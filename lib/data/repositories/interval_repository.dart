import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../../domain/entities/initial_interval.dart';

class IntervalRepository {
  final AppDatabase _db;
  IntervalRepository(this._db);

  Future<List<InitialInterval>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('initial_interval', orderBy: 'start_seconds ASC');
    return rows.map(InitialInterval.fromMap).toList();
  }

  Future<void> save(InitialInterval interval) async {
    final db = await _db.database;
    await db.insert('initial_interval', interval.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('initial_interval', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> replaceAll(List<InitialInterval> intervals) async {
    final db = await _db.database;
    await db.delete('initial_interval');
    for (final iv in intervals) {
      await db.insert('initial_interval', iv.toMap());
    }
  }
}
