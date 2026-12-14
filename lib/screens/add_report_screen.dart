
import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';

class AddReportScreen extends StatefulWidget {
  const AddReportScreen({super.key});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final BusRepository _repository = BusRepository();
  final _formKey = GlobalKey<FormState>();

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];

  int? _selectedLineId;
  int? _selectedStopId;

  String _selectedStatus = 'PASSAGE';
  int _crowdLevel = 1;

  bool _isLoading = true;
  bool _isSubmitting = false;

  final Map<String, String> _statusLabels = {
    'PASSAGE': 'Bus passé',
    'COMPLET': 'Bus complet',
    'RETARD': 'Retard',
    'PANNE': 'Panne',
  };

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  Future<void> _loadLines() async {
    try {
      final lines = await _repository.getLines();

      if (!mounted) return;

      setState(() {
        _lines = lines;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  Future<void> _onLineChanged(int? lineId) async {
    if (lineId == null) return;

    setState(() {
      _selectedLineId = lineId;
      _selectedStopId = null;
      _stops = [];
    });

    try {
      final stops = await _repository.getStopsByLine(lineId);

      if (!mounted) return;

      setState(() {
        _stops = stops;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement des arrêts : $e')),
      );
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLineId == null || _selectedStopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une ligne et un arrêt.'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final lastReport =
      await _repository.getLastReportForLine(_selectedLineId!);

      final now = DateTime.now();

      if (EtaCalculator.isSpam(lastReport, now)) {
        if (!mounted) return;

        setState(() {
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Un signalement récent existe déjà pour cette ligne. Attendez 2 minutes.',
            ),
            duration: Duration(seconds: 4),
          ),
        );
        return;
      }

      final report = Report(
        lineId: _selectedLineId!,
        stopId: _selectedStopId!,
        status: _selectedStatus,
        crowdLevel: _crowdLevel,
        createdAt: now,
      );

      await _repository.insertReport(report);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signalement ajouté avec succès !'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Signaler un bus'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _lines.isEmpty
          ? const Center(
        child: Text('Aucune ligne disponible dans la base de données.'),
      )
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Nouveau signalement',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Partagez les informations sur le passage du bus.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),

            DropdownButtonFormField<int>(
              initialValue: _selectedLineId,
              decoration: const InputDecoration(
                labelText: 'Ligne de bus',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.directions_bus),
              ),
              items: _lines
                  .where((line) => line.id != null)
                  .map((line) {
                return DropdownMenuItem<int>(
                  value: line.id!,
                  child: Text('${line.code} - ${line.name}'),
                );
              }).toList(),
              onChanged: _onLineChanged,
              validator: (value) {
                if (value == null) {
                  return 'Veuillez choisir une ligne.';
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<int>(
              initialValue: _selectedStopId,
              decoration: const InputDecoration(
                labelText: 'Arrêt',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              items: _stops
                  .where((stop) => stop.id != null)
                  .map((stop) {
                return DropdownMenuItem<int>(
                  value: stop.id!,
                  child: Text(stop.name),
                );
              }).toList(),
              onChanged: _selectedLineId == null
                  ? null
                  : (value) {
                setState(() {
                  _selectedStopId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Veuillez choisir un arrêt.';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'État du bus',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            ..._statusLabels.entries.map((entry) {
              return RadioListTile<String>(
                title: Text(entry.value),
                value: entry.key,
                groupValue: _selectedStatus,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedStatus = value;
                  });
                },
                contentPadding: EdgeInsets.zero,
              );
            }),

            const SizedBox(height: 16),

            const Text(
              "Niveau d'affluence",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Faible'),
                  selected: _crowdLevel == 1,
                  onSelected: (_) {
                    setState(() => _crowdLevel = 1);
                  },
                ),
                ChoiceChip(
                  label: const Text('Moyenne'),
                  selected: _crowdLevel == 2,
                  onSelected: (_) {
                    setState(() => _crowdLevel = 2);
                  },
                ),
                ChoiceChip(
                  label: const Text('Élevée'),
                  selected: _crowdLevel == 3,
                  onSelected: (_) {
                    setState(() => _crowdLevel = 3);
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitReport,
                icon: _isSubmitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.send),
                label: Text(
                  _isSubmitting
                      ? 'Enregistrement...'
                      : 'Envoyer le signalement',
                ),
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
}
