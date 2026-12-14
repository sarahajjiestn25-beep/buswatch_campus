// lib/services/eta_calculator.dart
import 'package:intl/intl.dart';

import '../models/bus_stop.dart';
import '../models/report.dart';

/// Algorithmes métier : calcul de l'ETA et contrôle anti-spam.
class EtaCalculator {
  /// Délai minimal (en minutes) entre deux signalements sur la même ligne.
  static const int antiSpamMinutes = 2;

  /// Calcule l'ETA des arrêts qui viennent APRÈS l'arrêt signalé.
  /// Clé = id de l'arrêt, valeur = heure d'arrivée estimée.
  static Map<int, DateTime> computeEtas(List<BusStop> stops, Report lastReport) {
    // 1. On trie les arrêts par ordre
    final tries = List<BusStop>.from(stops)
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    final etas = <int, DateTime>{};

    // 2. Position de l'arrêt où le bus a été vu
    final indexSignale = tries.indexWhere((s) => s.id == lastReport.stopId);
    if (indexSignale == -1) return etas;

    // 3. On part de l'heure du signalement et on ajoute les minutes inter-arrêts
    DateTime heureCourante = lastReport.createdAt;
    for (int i = indexSignale + 1; i < tries.length; i++) {
      heureCourante = heureCourante.add(Duration(minutes: tries[i].minsFromPrev));
      final id = tries[i].id;
      if (id != null) {
        etas[id] = heureCourante;
      }
    }
    return etas;
  }

  /// true si le dernier signalement de la ligne date de moins de 2 minutes.
  static bool isSpam(Report? lastReport, DateTime now) {
    if (lastReport == null) return false;
    final ecoule = now.difference(lastReport.createdAt);
    return ecoule < const Duration(minutes: antiSpamMinutes);
  }

  /// Formate une heure en "HH:mm" (ex. 08:16).
  static String formatHeure(DateTime date) => DateFormat('HH:mm').format(date);
}