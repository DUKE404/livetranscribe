import 'dart:convert';

import 'package:sqflite/sqflite.dart';

/// One finished run. [game] is a `GameId` name, or `mix` / `impossible`.
class Run {
  const Run({
    required this.game,
    required this.mode,
    required this.score,
    required this.at,
    this.level = 0,
    this.accuracy = 0,
    this.meanMs,
  });

  final String game;
  final String mode;

  /// 0-1000, or rounds survived for `impossible`.
  final int score;
  final DateTime at;
  final double level, accuracy;
  final int? meanMs;

  Map<String, Object?> toRow() => {
    'game': game,
    'mode': mode,
    'score': score,
    'at': at.millisecondsSinceEpoch,
    'level': level,
    'accuracy': accuracy,
    'mean_ms': meanMs,
  };

  static Run fromRow(Map<String, Object?> r) => Run(
    game: r['game']! as String,
    mode: r['mode']! as String,
    score: r['score']! as int,
    at: DateTime.fromMillisecondsSinceEpoch(r['at']! as int),
    level: (r['level']! as num).toDouble(),
    accuracy: (r['accuracy']! as num).toDouble(),
    meanMs: r['mean_ms'] as int?,
  );
}

/// SQLite with a write-through in-memory copy. Reads never touch the disk
/// after start-up, so the UI can be synchronous.
class Store {
  Store._(this._db, this.kv, this.runs);

  final Database _db;
  final Map<String, Object?> kv;
  final List<Run> runs;

  static const schemaVersion = 1;
  static const _keepInMemory = 5000;

  static Future<Store> open(String path, {DatabaseFactory? factory}) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        singleInstance: path != inMemoryDatabasePath,
        onCreate: (db, _) async {
          await db.execute('CREATE TABLE kv (k TEXT PRIMARY KEY, v TEXT NOT NULL)');
          await db.execute(
            'CREATE TABLE runs (id INTEGER PRIMARY KEY, game TEXT NOT NULL, mode TEXT NOT NULL, '
            'score INTEGER NOT NULL, at INTEGER NOT NULL, level REAL NOT NULL, accuracy REAL NOT NULL, mean_ms INTEGER)',
          );
          await db.execute('CREATE INDEX runs_at ON runs(at)');
        },
        // Add `if (from < 2) ...` steps here; never edit onCreate of a shipped version alone.
        onUpgrade: (db, from, to) async {},
      ),
    );
    final kv = {
      for (final r in await db.query('kv')) r['k']! as String: jsonDecode(r['v']! as String) as Object?,
    };
    final rows = await db.query('runs', orderBy: 'at DESC, id DESC', limit: _keepInMemory);
    return Store._(db, kv, rows.map(Run.fromRow).toList().reversed.toList());
  }

  T get<T>(String key, T fallback) {
    final v = kv[key];
    return v is T ? v : fallback;
  }

  Future<void> set(String key, Object? value) async {
    kv[key] = value;
    await _db.insert('kv', {'k': key, 'v': jsonEncode(value)}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> addRun(Run r) async {
    runs.add(r);
    await _db.insert('runs', r.toRow());
  }

  Future<void> close() => _db.close();
}
