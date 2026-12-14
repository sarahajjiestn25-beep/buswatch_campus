import 'package:sqflite/sqflite.dart';

class DemoSeeder {
  static Future<void> seed(Database db) async {
    final lines = [
      (
        code: 'L1',
        name: 'Ligne Campus',
        colorHex: '#E53935',
        stops: [
          (name: 'Gare Routière', minutes: 0),
          (name: 'Centre-Ville', minutes: 5),
          (name: 'Bibliothèque', minutes: 6),
          (name: 'Cité Universitaire', minutes: 8),
          (name: 'Faculté des Sciences', minutes: 4),
          (name: 'EST Nador', minutes: 6),
        ],
      ),
      (
        code: 'L2',
        name: 'Ligne Marché',
        colorHex: '#1E88E5',
        stops: [
          (name: 'Gare', minutes: 0),
          (name: 'Marché Central', minutes: 4),
          (name: 'Hôpital', minutes: 7),
          (name: 'Lycée', minutes: 5),
          (name: 'Résidence Universitaire', minutes: 8),
          (name: 'Campus Nord', minutes: 6),
        ],
      ),
      (
        code: 'L3',
        name: 'Ligne Stade',
        colorHex: '#43A047',
        stops: [
          (name: 'Place de la Gare', minutes: 0),
          (name: 'Stade Municipal', minutes: 6),
          (name: 'Faculté des Lettres', minutes: 5),
          (name: 'Résidence Al Amal', minutes: 7),
          (name: 'Campus Sud', minutes: 4),
        ],
      ),
      (
        code: 'L4',
        name: 'Ligne Littoral',
        colorHex: '#8E24AA',
        stops: [
          (name: 'Gare Routière', minutes: 0),
          (name: 'Port', minutes: 8),
          (name: 'Marché Municipal', minutes: 5),
          (name: 'Bibliothèque Annexe', minutes: 6),
          (name: 'Faculté de Droit', minutes: 4),
          (name: 'Cité des Étudiants', minutes: 7),
          (name: 'Campus Est', minutes: 5),
        ],
      ),
    ];

    await db.transaction((transaction) async {
      for (final line in lines) {
        final lineId = await transaction.insert('bus_lines', {
          'code': line.code,
          'name': line.name,
          'color_hex': line.colorHex,
        });

        for (var index = 0; index < line.stops.length; index++) {
          final stop = line.stops[index];
          await transaction.insert('bus_stops', {
            'line_id': lineId,
            'name': stop.name,
            'stop_order': index + 1,
            'mins_from_prev': stop.minutes,
          });
        }
      }
    });
  }
}
