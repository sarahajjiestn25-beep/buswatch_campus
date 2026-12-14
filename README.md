# BusWatch Campus

Application mobile collaborative de suivi des bus universitaires, développée avec **Flutter & Dart**.

> Projet du module **Développement Mobile** : Filière Ingénierie Logicielle et Cybersécurité (ILCS), Semestre 3, Département IT2I, École Supérieure de Technologie de Nador (Université Mohammed Premier, Oujda).

## 1. Présentation

Les lignes de bus qui desservent le campus, les facultés et les cités universitaires n'offrent pas de suivi GPS en temps réel. Les étudiants attendent aux arrêts sans savoir si le bus est déjà passé, s'il est en retard, complet ou en panne.

**BusWatch Campus** permet aux étudiants de **partager la position et l'état des bus**. L'application calcule automatiquement l'**heure d'arrivée estimée (ETA)** aux arrêts suivants.

### Les deux actions principales

1. **Consulter une ligne** : l'étudiant choisit une ligne et voit la liste ordonnée des arrêts, l'arrêt où le bus a été vu, son état, son niveau d'affluence et l'ETA des arrêts suivants.
2. **Publier un signalement rapide** : en quelques choix, l'étudiant indique la ligne, l'arrêt, l'état du bus (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et l'affluence (de 1 : faible à 3 : élevée).

## 2. Périmètre réalisé (groupe de 3 : socle de base)

- Base locale **SQLite** avec jeu de données initial (4 lignes, 5 à 7 arrêts par ligne).
- **Écran d'accueil** : liste des lignes, barre de recherche (par ligne ou par arrêt) et derniers signalements.
- **Écran détail d'une ligne** : arrêts ordonnés, position du dernier bus et calcul de l'ETA.
- **Formulaire de signalement rapide** avec contrôle **anti-spam** : un nouveau signalement sur la même ligne est bloqué pendant 2 minutes.

## 3. Captures d'écran

<table width="100%">
  <tr>
    <th width="50%">Accueil (lignes, recherche)</th>
    <th width="50%">Derniers signalements et bouton « Signaler un bus »</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/accueil.png" width="240" alt="Accueil"></td>
    <td align="center"><img src="docs/screenshots/signalements.png" width="240" alt="Signalements"></td>
  </tr>
</table>

<table width="100%">
  <tr>
    <th width="50%">Détail d'une ligne (ETA)</th>
    <th width="50%">Formulaire de signalement</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/detail_ligne.png" width="240" alt="Détail"></td>
    <td align="center"><img src="docs/screenshots/formulaire.png" width="240" alt="Formulaire"></td>
  </tr>
</table>




## 4. Calcul de l'ETA

L'application additionne les durées entre arrêts (`mins_from_prev`) à partir de l'arrêt où le bus a été signalé.

Exemple : bus signalé à **Centre-Ville** à **08:10** (état `PASSAGE`) sur la ligne L1 :

| Arrêt | Minutes depuis l'arrêt précédent | ETA |
|---|---|---|
| Bibliothèque | +6 | 08:16 |
| Cité Universitaire | +8 | 08:24 |
| Faculté des Sciences | +4 | 08:28 |

Implémentation : `DateTime.add(Duration(minutes: ...))` et formatage `HH:mm` avec le package `intl`.

## 5. Architecture et structure du projet

Architecture en trois couches : **UI / Services / Data**.

```
lib/
├── models/      # Classes de données (toMap / fromMap)
│   ├── bus_line.dart
│   ├── bus_stop.dart
│   └── report.dart
├── data/        # Accès aux données SQLite
│   ├── db_helper.dart        # Ouverture de la base et création des tables
│   ├── demo_seeder.dart      # Données de démonstration (premier lancement)
│   └── bus_repository.dart   # Point d'accès unique aux données
├── services/    # Logique métier
│   └── eta_calculator.dart   # Calcul de l'ETA et vérification anti-spam
├── screens/     # Écrans de l'application
│   ├── home_screen.dart
│   ├── line_detail_screen.dart
│   └── add_report_screen.dart
├── widgets/     # Widgets réutilisables
├── dev/
│   └── data_check_main.dart  # Point d'entrée de test de la couche données
└── main.dart
```

### Structure de la base de données (3 tables)

| Table | Colonnes |
|---|---|
| `bus_lines` | `id` (PK), `code`, `name`, `color_hex` |
| `bus_stops` | `id` (PK), `line_id` (FK), `name`, `stop_order`, `mins_from_prev` |
| `reports` | `id` (PK), `line_id` (FK), `stop_id` (FK), `status`, `crowd_level` (1 à 3), `created_at` (ISO-8601) |

Une ligne dessert plusieurs arrêts ordonnés, et chaque signalement référence une ligne et un arrêt.

### Données de démonstration

Au premier lancement, `demo_seeder.dart` insère 4 lignes (L1 à L4) et 24 arrêts. La ligne L1 reproduit l'exemple du cahier des charges (Gare Routière, Centre-Ville, Bibliothèque, Cité Universitaire, Faculté des Sciences, EST Nador).

## 6. Packages utilisés

| Package | Rôle |
|---|---|
| `sqflite` | Base de données SQLite locale |
| `path` | Construction du chemin du fichier de base de données |
| `intl` | Formatage des heures (`HH:mm`) |

## 7. Lancer l'application

### Prérequis

- Flutter SDK (vérifier avec `flutter doctor`)
- Android Studio avec le SDK Android et le **NDK 28.2.13676358**
- Un téléphone Android (débogage USB activé) ou un émulateur

### Étapes

```bash
git clone https://github.com/sarahajjiestn25-beep/buswatch_campus.git
cd buswatch_campus
flutter pub get
flutter run
```

Choisir l'appareil Android dans la liste. L'application utilise `sqflite` : elle doit être lancée sur **Android** (pas sur Chrome ni Windows).

### Vérifier uniquement la couche données

```bash
flutter run -t lib/dev/data_check_main.dart
```

Les lignes, les arrêts, la recherche et un signalement de test s'affichent dans la console.

### Générer l'APK

```bash
flutter build apk --release
```

Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

### Problème courant

Si le build Android échoue avec « NDK not found », installer le NDK `28.2.13676358` depuis Android Studio : *SDK Manager → SDK Tools → NDK (Side by side) → Show Package Details*.

## 8. Équipe et répartition du travail

| Membre | Responsabilités | Fichiers principaux |
|---|---|---|
| **Sara** | Couche données : models, base SQLite, données de démonstration, repository | `models/*`, `data/*` |
| **Ibtihal** | Logique métier et écran détail de ligne : calcul de l'ETA, anti-spam | `services/eta_calculator.dart`, `screens/line_detail_screen.dart` |
| **Salma** | Écran d'accueil, recherche, formulaire de signalement, navigation | `screens/home_screen.dart`, `screens/add_report_screen.dart`, `widgets/*`, `main.dart` |

Tous les membres ont participé aux tests, au rapport et à la présentation.

## 9. Organisation Git

- Dépôt GitHub commun, tous les membres sont collaborateurs.
- Une branche par fonctionnalité (`feat/data-sqlite`, `feat/data-imp`, `feat/eta-line-detail`, `feat/home-report-form`), fusionnée vers `main` par Pull Request.
- Messages de commit au format `feat: ...`, `test: ...`, `chore: ...`, `docs: ...`.

## 10. Livrables (soutenance du mercredi 16 décembre)

1. Dépôt GitHub avec ce `README.md` et l'historique des commits
2. Exécutable Android `app-release.apk`
3. Rapport de projet (PDF) avec le tableau « Qui a fait quoi »
4. Présentation et démonstration en direct (consultation d'une ligne, ajout d'un signalement, vérification de l'ETA)
