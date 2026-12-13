import 'db_helper.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

class BusRepository {
  Future<List<BusLine>> getLines() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_lines', orderBy: 'code ASC');
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusLine>> searchLines(String query) async {
    if (query.trim().isEmpty) {
      return getLines();
    }

    final db = await DbHelper.instance.database;
    final pattern = '%${query.trim()}%';
    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT bus_lines.*
      FROM bus_lines
      LEFT JOIN bus_stops ON bus_stops.line_id = bus_lines.id
      WHERE bus_lines.code LIKE ? COLLATE NOCASE
        OR bus_lines.name LIKE ? COLLATE NOCASE
        OR bus_stops.name LIKE ? COLLATE NOCASE
      ORDER BY bus_lines.code ASC
      ''',
      [pattern, pattern, pattern],
    );
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getStopsByLine(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  Future<Report?> getLastReportForLine(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Report.fromMap(rows.first);
  }

  Future<List<Report>> getLatestReports({int limit = 10}) async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery(
      'SELECT * FROM reports ORDER BY created_at DESC LIMIT ?',
      [limit],
    );
    return rows.map(Report.fromMap).toList();
  }

  Future<int> insertReport(Report r) async {
    final db = await DbHelper.instance.database;
    final values = r.toMap()..remove('id');
    return db.insert('reports', values);
  }
}
