import 'dart:math';

class Expense {
  final int? id;
  final String uuid; // id global (para sync futuro)
  final String description;
  final double value;
  final DateTime date;
  final DateTime updatedAt; // timestamp da última alteração
  final bool deleted; // tombstone

  Expense({
    this.id,
    required this.uuid,
    required this.description,
    required this.value,
    required this.date,
    required this.updatedAt,
    this.deleted = false,
  });

  // fábrica para criar um novo item localmente
  factory Expense.create({
    required String description,
    required double value,
    DateTime? date,
  }) {
    final now = DateTime.now().toUtc();
    final uid =
        'local-${now.microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    return Expense(
      uuid: uid,
      description: description,
      value: value,
      date: date ?? now,
      updatedAt: now,
      deleted: false,
    );
  }

  Expense copyWith({
    int? id,
    String? uuid,
    String? description,
    double? value,
    DateTime? date,
    DateTime? updatedAt,
    bool? deleted,
  }) {
    return Expense(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      description: description ?? this.description,
      value: value ?? this.value,
      date: date ?? this.date,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'uuid': uuid,
    'description': description,
    'value': value,
    'date': date.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'deleted': deleted ? 1 : 0,
  };

  static Expense fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'] as int?,
    uuid: map['uuid'] as String,
    description: map['description'] as String,
    value: (map['value'] as num).toDouble(),
    date: DateTime.parse(map['date'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
    deleted: (map['deleted'] as int) == 1,
  );
}
