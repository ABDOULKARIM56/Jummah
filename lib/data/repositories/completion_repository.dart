import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../../domain/entities/completed_interval.dart';

class CompletionRepository {
  final AppDatabase _db;
  CompletionRepository(this._db);

  Future<List<CompletedInterval>> forSession(String sessionId) async {
    final db = await _db.database;
    final rows = await db.query('completed_interval',
        where: 'friday_session_id = ?',
        whereArgs: [sessionId],
        orderBy: 'start_seconds ASC');
    return rows.map(CompletedInterval.fromMap).toList();
  }

  Future<List<CompletedInterval>> all() async {
    final db = await _db.database;
    final rows = await db.query('completed_interval', orderBy: 'created_at DESC');
    return rows.map(CompletedInterval.fromMap).toList();
  }

  Future<void> save(CompletedInterval c) async {
    final db = await _db.database;
    await db.insert('completed_interval', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('completed_interval', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> totalCompletedSeconds() async {
    final db = await _db.database;
    final rows = await db
        .rawQuery('SELECT COALESCE(SUM(duration_seconds),0) AS s FROM completed_interval');
    return (rows.first['s'] as int?) ?? 0;
  }
}
