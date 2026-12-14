
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  Color get statusColor {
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

  String get statusText {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
