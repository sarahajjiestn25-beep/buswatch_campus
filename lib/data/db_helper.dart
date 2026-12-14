import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_seeder.dart';

class DbHelper {
  DbHelper._();

  static final DbHelper instance = DbHelper._();

  factory DbHelper() => instance;

  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final databasePath = join(await getDatabasesPath(), 'buswatch.db');

    return openDatabase(
      databasePath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bus_lines (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL,
            name TEXT NOT NULL,
            color_hex TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE bus_stops (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            stop_order INTEGER NOT NULL,
            mins_from_prev INTEGER NOT NULL,
            FOREIGN KEY(line_id) REFERENCES bus_lines(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            line_id INTEGER NOT NULL,
            stop_id INTEGER NOT NULL,
            status TEXT NOT NULL,
            crowd_level INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY(line_id) REFERENCES bus_lines(id),
            FOREIGN KEY(stop_id) REFERENCES bus_stops(id)
          )
        ''');
        await DemoSeeder.seed(db);
      },
    );
  }
}
