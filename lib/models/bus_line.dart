class BusLine {
  final int? id;
  final String code;
  final String name;
  final String colorHex;

  const BusLine({
    this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'color_hex': colorHex,
    };
  }

  factory BusLine.fromMap(Map<String, Object?> map) {
    return BusLine(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      colorHex: map['color_hex'] as String,
    );
  }
}
