
import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BusRepository _repository = BusRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<BusLine>> _linesFuture;
  late Future<List<Report>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _linesFuture = _repository.getLines();
    _reportsFuture = _repository.getLatestReports(limit: 5);
  }

  void _search(String query) {
    setState(() {
      _linesFuture = _repository.searchLines(query);
    });
  }

  Future<void> _openAddReport() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddReportScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(_loadData);
    }
  }

  Color _lineColor(String hex) {
    try {
      String value = hex.replaceAll('#', '').replaceAll('0x', '');
      if (value.length == 6) value = 'FF$value';
      return Color(int.parse(value, radix: 16));
    } catch (_) {
      return Colors.blue;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'PASSAGE':
        return 'Bus passé';
      case 'COMPLET':
        return 'Bus complet';
      case 'RETARD':
        return 'Retard';
      case 'PANNE':
        return 'Panne';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PASSAGE':
        return Colors.green;
      case 'COMPLET':
        return Colors.orange;
      case 'RETARD':
        return Colors.deepOrange;
      case 'PANNE':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BusWatch Campus'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(_loadData);
          await Future.wait([
            _linesFuture,
            _reportsFuture,
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Bienvenue sur BusWatch Campus',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Consultez les lignes et partagez les informations sur les bus.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lignes de bus',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                  child: const Text('Actualiser'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            FutureBuilder<List<BusLine>>(
              future: _linesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _errorMessage(
                    'Erreur lors du chargement des lignes : ${snapshot.error}',
                  );
                }

                final lines = snapshot.data ?? [];

                if (lines.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Aucune ligne trouvée.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return Column(
                  children: lines.map((line) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _lineColor(line.colorHex),
                          child: const Icon(
                            Icons.directions_bus,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          line.code,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(line.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LineDetailScreen(line: line),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'Derniers signalements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            FutureBuilder<List<Report>>(
              future: _reportsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _errorMessage(
                    'Erreur lors du chargement des signalements : ${snapshot.error}',
                  );
                }

                final reports = snapshot.data ?? [];

                if (reports.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Aucun signalement pour le moment.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return Column(
                  children: reports.map((report) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: _statusColor(report.status),
                        ),
                        title: Text(_statusLabel(report.status)),
                        subtitle: Text(
                          'Ligne ID : ${report.lineId} • Arrêt ID : ${report.stopId}\n'
                              'Affluence : ${report.crowdLevel}/3',
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          EtaCalculator.formatHeure(report.createdAt),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openAddReport,
                icon: const Icon(Icons.add),
                label: const Text('Signaler un bus'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorMessage(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}
