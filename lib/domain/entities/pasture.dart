class Pasture {
  final String id;
  final String name;
  final double? areaHectares;
  final String? grassType;
  final int? capacity;
  final PastureStatus status;
  final String? location;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Campo calculado - número de animales actuales
  final int currentAnimalsCount;

  Pasture({
    required this.id,
    required this.name,
    this.areaHectares,
    this.grassType,
    this.capacity,
    this.status = PastureStatus.available,
    this.location,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.currentAnimalsCount = 0,
  });

  // Verifica si el potrero puede aceptar más animales
  bool get canAcceptMoreAnimals {
    if (capacity == null) return status == PastureStatus.available;
    return currentAnimalsCount < capacity! && status == PastureStatus.available;
  }

  // Porcentaje de ocupación
  double? get occupancyPercentage {
    if (capacity == null || capacity == 0) return null;
    return (currentAnimalsCount / capacity!) * 100;
  }

  // Densidad de animales por hectárea
  double? get animalDensity {
    if (areaHectares == null || areaHectares == 0) return null;
    return currentAnimalsCount / areaHectares!;
  }

  Pasture copyWith({
    String? id,
    String? name,
    double? areaHectares,
    String? grassType,
    int? capacity,
    PastureStatus? status,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? currentAnimalsCount,
  }) {
    return Pasture(
      id: id ?? this.id,
      name: name ?? this.name,
      areaHectares: areaHectares ?? this.areaHectares,
      grassType: grassType ?? this.grassType,
      capacity: capacity ?? this.capacity,
      status: status ?? this.status,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      currentAnimalsCount: currentAnimalsCount ?? this.currentAnimalsCount,
    );
  }
}

enum PastureStatus {
  available('disponible'),
  occupied('ocupado'),
  resting('descanso'),
  maintenance('mantenimiento');

  const PastureStatus(this.value);
  final String value;

  static PastureStatus fromString(String value) {
    return PastureStatus.values.firstWhere((status) => status.value == value);
  }
}
