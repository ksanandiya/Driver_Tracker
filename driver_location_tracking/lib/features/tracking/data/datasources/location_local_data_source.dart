import 'package:sqflite/sqflite.dart';

/// SQLite access. The factory is injected so tests can use the FFI engine.
class LocationLocalDataSource {
  LocationLocalDataSource._(this._db);

  static const _table = 'locations';

  final Database _db;

  static Future<LocationLocalDataSource> open({
    required DatabaseFactory factory,
    required String path,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              driver_id TEXT NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              speed REAL NOT NULL,
              captured_at INTEGER NOT NULL,
              status TEXT NOT NULL,
              attempts INTEGER NOT NULL,
              next_attempt_at INTEGER,
              last_error TEXT
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_locations_queue ON $_table (status, captured_at)',
          );
        },
      ),
    );
    return LocationLocalDataSource._(db);
  }

  Future<void> insertIfAbsent(Map<String, Object?> row) => _db.insert(
        _table,
        row,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

  Future<List<Map<String, Object?>>> queryDue(int now, int limit) => _db.query(
        _table,
        where: "status = 'pending' AND "
            '(next_attempt_at IS NULL OR next_attempt_at <= ?)',
        whereArgs: [now],
        orderBy: 'captured_at ASC',
        limit: limit,
      );

  Future<List<Map<String, Object?>>> queryRecent(int limit) =>
      _db.query(_table, orderBy: 'captured_at DESC', limit: limit);

  Future<Map<String, int>> countByStatus() async {
    final rows = await _db.rawQuery(
      'SELECT status, COUNT(*) AS total FROM $_table GROUP BY status',
    );
    return {
      for (final row in rows) row['status']! as String: row['total']! as int,
    };
  }

  Future<int?> minNextAttemptAt() async {
    final rows = await _db.rawQuery(
      'SELECT MIN(next_attempt_at) AS next FROM $_table '
      "WHERE status = 'pending'",
    );
    return rows.first['next'] as int?;
  }

  Future<void> updateById(String id, Map<String, Object?> values) =>
      _db.update(_table, values, where: 'id = ?', whereArgs: [id]);

  Future<void> updateByStatus(String status, Map<String, Object?> values) =>
      _db.update(_table, values, where: 'status = ?', whereArgs: [status]);

  Future<void> close() => _db.close();
}
