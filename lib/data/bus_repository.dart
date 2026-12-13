import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

class BusRepository {
  Future<List<BusLine>> getLines() {
    throw UnimplementedError();
  }

  Future<List<BusLine>> searchLines(String query) {
    throw UnimplementedError();
  }

  Future<List<BusStop>> getStopsByLine(int lineId) {
    throw UnimplementedError();
  }

  Future<Report?> getLastReportForLine(int lineId) {
    throw UnimplementedError();
  }

  Future<List<Report>> getLatestReports({int limit = 10}) {
    throw UnimplementedError();
  }

  Future<int> insertReport(Report r) {
    throw UnimplementedError();
  }
}
