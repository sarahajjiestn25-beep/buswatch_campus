// ignore_for_file: avoid_print

import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/report.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = BusRepository();
  final lines = await repository.getLines();
  print('Toutes les lignes : ${lines.map((line) => line.toMap()).toList()}');

  final stops = await repository.getStopsByLine(1);
  print('Arrêts de la ligne 1 : ${stops.map((stop) => stop.toMap()).toList()}');

  final searchResults = await repository.searchLines('biblio');
  print('Résultats de la recherche "biblio" : '
      '${searchResults.map((line) => line.toMap()).toList()}');

  final centreVille = stops.firstWhere(
    (stop) => stop.name == 'Centre-Ville',
  );
  final stopId = centreVille.id;
  if (stopId == null) {
    throw StateError('L’arrêt Centre-Ville ne possède pas d’identifiant.');
  }

  final reportId = await repository.insertReport(
    Report(
      lineId: 1,
      stopId: stopId,
      status: 'PASSAGE',
      crowdLevel: 2,
      createdAt: DateTime.now(),
    ),
  );
  print('Identifiant du signalement inséré : $reportId');

  final lastReport = await repository.getLastReportForLine(1);
  print('Dernier signalement de la ligne 1 : ${lastReport?.toMap()}');

  final latestReports = await repository.getLatestReports();
  print('Derniers signalements : '
      '${latestReports.map((report) => report.toMap()).toList()}');

  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Vérification de la couche données'),
        ),
      ),
    ),
  );
}
