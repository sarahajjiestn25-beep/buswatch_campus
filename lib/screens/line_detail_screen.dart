// lib/screens/line_detail_screen.dart
import 'package:flutter/material.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';

/// Écran détail d'une ligne : liste ordonnée des arrêts,
/// arrêt où le bus a été vu, et ETA des arrêts suivants.
class LineDetailScreen extends StatefulWidget {
  final BusLine line; // la ligne choisie sur l'écran d'accueil

  const LineDetailScreen({super.key, required this.line});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  late Future<_DonneesLigne> _futureDonnees;

  @override
  void initState() {
    super.initState();
    _futureDonnees = _charger();
  }

  /// Charge les données de la ligne.
  /// ÉTAPE 3A : données FACTICES.
  /// ÉTAPE 3B : on remplacera ce contenu par les appels au vrai BusRepository.
  Future<_DonneesLigne> _charger() async {
    await Future.delayed(const Duration(milliseconds: 300)); // simule la base de données
    final idLigne = widget.line.id ?? 1;

    final arrets = [
      BusStop(id: 1, lineId: idLigne, name: 'Gare Routière', stopOrder: 1, minsFromPrev: 0),
      BusStop(id: 2, lineId: idLigne, name: 'Centre-Ville', stopOrder: 2, minsFromPrev: 5),
      BusStop(id: 3, lineId: idLigne, name: 'Bibliothèque', stopOrder: 3, minsFromPrev: 6),
      BusStop(id: 4, lineId: idLigne, name: 'Cité Universitaire', stopOrder: 4, minsFromPrev: 8),
      BusStop(id: 5, lineId: idLigne, name: 'Faculté des Sciences', stopOrder: 5, minsFromPrev: 4),
    ];

    // Bus signalé à Centre-Ville (id 2) à 08:10 : l'exemple du cahier des charges
    final dernier = Report(
      id: 1,
      lineId: idLigne,
      stopId: 2,
      status: 'PASSAGE',
      crowdLevel: 2,
      createdAt: DateTime(2026, 12, 16, 8, 10),
    );

    return _DonneesLigne(arrets, dernier);
  }

  @override
  Widget build(BuildContext context) {
    final couleur = _couleurDepuisHex(widget.line.colorHex);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.line.code} · ${widget.line.name}'),
        backgroundColor: couleur,
        foregroundColor: Colors.white,
      ),
      // FutureBuilder : affiche un chargement, puis les données (ou une erreur)
      body: FutureBuilder<_DonneesLigne>(
        future: _futureDonnees,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          return _construireContenu(snapshot.data!, couleur);
        },
      ),
    );
  }

  /// Résumé du dernier signalement + liste des arrêts.
  Widget _construireContenu(_DonneesLigne donnees, Color couleur) {
    final arrets = donnees.arrets;
    final dernier = donnees.dernierSignalement;

    // ETA des arrêts suivants (vide s'il n'y a pas de signalement ou si le bus est en panne)
    final etas = (dernier != null && dernier.status != 'PANNE')
        ? EtaCalculator.computeEtas(arrets, dernier)
        : <int, DateTime>{};

    // Ordre (position) de l'arrêt signalé : 0 s'il n'y a aucun signalement
    int ordreSignale = 0;
    if (dernier != null) {
      for (final a in arrets) {
        if (a.id == dernier.stopId) ordreSignale = a.stopOrder;
      }
    }

    return Column(
      children: [
        _construireResume(arrets, dernier, couleur),
        Expanded(
          child: ListView.builder(
            itemCount: arrets.length,
            itemBuilder: (context, index) {
              final arret = arrets[index];
              final eta = etas[arret.id];
              final dejaPasse = arret.stopOrder < ordreSignale;

              String sousTitre;
              String? heureEta;
              bool estSignale = false;

              if (dernier != null && arret.id == dernier.stopId) {
                // L'arrêt où le bus a été vu
                estSignale = true;
                sousTitre = 'Bus vu ici à ${EtaCalculator.formatHeure(dernier.createdAt)}'
                    ' · ${_libelleEtat(dernier.status)}'
                    ' · Affluence ${_libelleAffluence(dernier.crowdLevel)}';
              } else if (dernier == null) {
                sousTitre = 'Aucun signalement pour le moment';
              } else if (dejaPasse) {
                sousTitre = 'Déjà passé';
              } else if (dernier.status == 'PANNE') {
                sousTitre = 'ETA indisponible (bus en panne)';
              } else if (eta != null) {
                sousTitre = 'Arrivée estimée';
                heureEta = EtaCalculator.formatHeure(eta);
              } else {
                sousTitre = 'ETA indisponible';
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                color: estSignale ? couleur.withValues(alpha: 0.15) : null,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                    estSignale ? couleur : (dejaPasse ? Colors.grey : Colors.blueGrey),
                    foregroundColor: Colors.white,
                    child: estSignale
                        ? const Icon(Icons.directions_bus)
                        : Text('${arret.stopOrder}'),
                  ),
                  title: Text(
                    arret.name,
                    style: TextStyle(
                      fontWeight: estSignale ? FontWeight.bold : FontWeight.normal,
                      color: dejaPasse ? Colors.grey : null,
                    ),
                  ),
                  subtitle: Text(sousTitre),
                  trailing: heureEta == null
                      ? null
                      : Text(
                    heureEta,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Bandeau en haut : résumé du dernier signalement de la ligne.
  Widget _construireResume(List<BusStop> arrets, Report? dernier, Color couleur) {
    String texte;
    if (dernier == null) {
      texte = 'Aucun signalement récent sur cette ligne.';
    } else {
      String nomArret = '?';
      for (final a in arrets) {
        if (a.id == dernier.stopId) nomArret = a.name;
      }
      texte = 'Dernier signalement : $nomArret à ${EtaCalculator.formatHeure(dernier.createdAt)}\n'
          'État : ${_libelleEtat(dernier.status)} · Affluence : ${_libelleAffluence(dernier.crowdLevel)}';
    }
    return Container(
      width: double.infinity,
      color: couleur.withValues(alpha: 0.1),
      padding: const EdgeInsets.all(12),
      child: Text(texte),
    );
  }

  /// Texte lisible pour l'état du bus.
  String _libelleEtat(String status) {
    switch (status) {
      case 'PASSAGE':
        return "À l'heure";
      case 'COMPLET':
        return 'Complet';
      case 'RETARD':
        return 'En retard';
      case 'PANNE':
        return 'En panne';
      default:
        return status;
    }
  }

  /// Texte lisible pour le niveau d'affluence (1 à 3).
  String _libelleAffluence(int niveau) {
    switch (niveau) {
      case 1:
        return 'Faible (1/3)';
      case 2:
        return 'Moyenne (2/3)';
      case 3:
        return 'Élevée (3/3)';
      default:
        return '$niveau';
    }
  }

  /// Convertit "#1565C0" en Color (bleu par défaut si le format est invalide).
  Color _couleurDepuisHex(String hex) {
    try {
      final propre = hex.replaceAll('#', '');
      return Color(int.parse('FF$propre', radix: 16));
    } catch (_) {
      return Colors.blue;
    }
  }
}

/// Petite classe qui regroupe ce que l'écran doit charger.
class _DonneesLigne {
  final List<BusStop> arrets;
  final Report? dernierSignalement;

  _DonneesLigne(this.arrets, this.dernierSignalement);
}