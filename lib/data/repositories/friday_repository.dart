import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../../domain/entities/friday_session.dart';

class FridayRepository {
  final AppDatabase _db;
  FridayRepository(this._db);

  Future<List<FridaySession>> getAll() async {
    final db = await _db.database;
    final rows = await db.query('friday_session', orderBy: 'date DESC');
    return rows.map(FridaySession.fromMap).toList();
  }

  Future<FridaySession?> getById(String id) async {
    final db = await _db.database;
    final rows = await db.query('friday_session',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return FridaySession.fromMap(rows.first);
  }

  Future<FridaySession?> getByDate(DateTime date) async {
    final db = await _db.database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final rows = await db.query(
      'friday_session',
      where: 'date >= ? AND date < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FridaySession.fromMap(rows.first);
  }

  Future<void> save(FridaySession session) async {
    final db = await _db.database;
    await db.insert('friday_session', session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('friday_session', where: 'id = ?', whereArgs: [id]);
  }
}
