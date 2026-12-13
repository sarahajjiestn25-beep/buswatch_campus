class Report {
  static const List<String> statuses = [
    'PASSAGE',
    'COMPLET',
    'RETARD',
    'PANNE',
  ];

  final int? id;
  final int lineId;
  final int stopId;
  final String status;
  final int crowdLevel;
  final DateTime createdAt;

  Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
  }) {
    if (crowdLevel < 1 || crowdLevel > 3) {
      throw ArgumentError.value(crowdLevel, 'crowdLevel', 'Doit être entre 1 et 3');
    }
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'line_id': lineId,
      'stop_id': stopId,
      'status': status,
      'crowd_level': crowdLevel,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Report.fromMap(Map<String, Object?> map) {
    return Report(
      id: map['id'] as int?,
      lineId: map['line_id'] as int,
      stopId: map['stop_id'] as int,
      status: map['status'] as String,
      crowdLevel: map['crowd_level'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
