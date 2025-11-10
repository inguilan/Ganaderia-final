class ProductionRecord {
  final String id;
  final String animalId;
  final DateTime recordDate;
  final ProductionType recordType;
  final double? weightKg;
  final double? milkLiters;
  final MilkingSession? milkSession;
  final String? notes;
  final String? recordedBy;
  final DateTime createdAt;

  // Datos del animal (para mostrar en la UI)
  final String? animalTag;
  final String? animalName;

  ProductionRecord({
    required this.id,
    required this.animalId,
    required this.recordDate,
    required this.recordType,
    this.weightKg,
    this.milkLiters,
    this.milkSession,
    this.notes,
    this.recordedBy,
    required this.createdAt,
    this.animalTag,
    this.animalName,
  });

  // Validación de datos según el tipo de registro
  bool get isValid {
    switch (recordType) {
      case ProductionType.weight:
        return weightKg != null && weightKg! > 0;
      case ProductionType.milk:
        return milkLiters != null && milkLiters! > 0;
    }
  }

  // Obtiene el valor principal del registro
  double? get mainValue {
    switch (recordType) {
      case ProductionType.weight:
        return weightKg;
      case ProductionType.milk:
        return milkLiters;
    }
  }

  // Obtiene la unidad de medida
  String get unit {
    switch (recordType) {
      case ProductionType.weight:
        return 'kg';
      case ProductionType.milk:
        return 'L';
    }
  }

  // Descripción completa del registro
  String get description {
    final value = mainValue?.toStringAsFixed(1) ?? '0';
    final type = recordType == ProductionType.weight ? 'Peso' : 'Leche';
    final session = milkSession != null ? ' (${milkSession!.displayName})' : '';
    return '$type: $value $unit$session';
  }

  ProductionRecord copyWith({
    String? id,
    String? animalId,
    DateTime? recordDate,
    ProductionType? recordType,
    double? weightKg,
    double? milkLiters,
    MilkingSession? milkSession,
    String? notes,
    String? recordedBy,
    DateTime? createdAt,
    String? animalTag,
    String? animalName,
  }) {
    return ProductionRecord(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      recordDate: recordDate ?? this.recordDate,
      recordType: recordType ?? this.recordType,
      weightKg: weightKg ?? this.weightKg,
      milkLiters: milkLiters ?? this.milkLiters,
      milkSession: milkSession ?? this.milkSession,
      notes: notes ?? this.notes,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
      animalTag: animalTag ?? this.animalTag,
      animalName: animalName ?? this.animalName,
    );
  }
}

enum ProductionType {
  weight('peso'),
  milk('leche');

  const ProductionType(this.value);
  final String value;

  static ProductionType fromString(String value) {
    return ProductionType.values.firstWhere((type) => type.value == value);
  }

  String get displayName {
    switch (this) {
      case ProductionType.weight:
        return 'Peso';
      case ProductionType.milk:
        return 'Leche';
    }
  }
}

enum MilkingSession {
  morning('mañana'),
  afternoon('tarde'),
  evening('noche');

  const MilkingSession(this.value);
  final String value;

  static MilkingSession fromString(String value) {
    return MilkingSession.values.firstWhere(
      (session) => session.value == value,
    );
  }

  String get displayName {
    switch (this) {
      case MilkingSession.morning:
        return 'Mañana';
      case MilkingSession.afternoon:
        return 'Tarde';
      case MilkingSession.evening:
        return 'Noche';
    }
  }
}
