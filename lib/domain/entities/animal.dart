class Animal {
  final String id;
  final String tag; // Número de identificación
  final String? name;
  final AnimalType type;
  final String? breed;
  final DateTime? birthDate;
  final Gender gender;
  final String? motherId;
  final String? fatherId;
  final double? currentWeight;
  final AnimalStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Campos calculados
  final String? currentPastureName;
  final String? currentPastureId;
  final DateTime? pastureAssignedDate;

  Animal({
    required this.id,
    required this.tag,
    this.name,
    required this.type,
    this.breed,
    this.birthDate,
    required this.gender,
    this.motherId,
    this.fatherId,
    this.currentWeight,
    this.status = AnimalStatus.active,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.currentPastureName,
    this.currentPastureId,
    this.pastureAssignedDate,
  });

  // Calcula la edad del animal en días
  int? get ageInDays {
    if (birthDate == null) return null;
    return DateTime.now().difference(birthDate!).inDays;
  }

  // Calcula la edad en formato legible
  String? get ageString {
    if (birthDate == null) return null;
    final age = ageInDays!;
    if (age < 30) return '$age días';
    if (age < 365) return '${(age / 30).round()} meses';
    return '${(age / 365).round()} años';
  }

  // Verifica si es un ternero (menos de 1 año)
  bool get isCalf => ageInDays != null && ageInDays! < 365;

  // Verifica si puede producir leche
  bool get canProduceMilk => type == AnimalType.cow && gender == Gender.female;

  Animal copyWith({
    String? id,
    String? tag,
    String? name,
    AnimalType? type,
    String? breed,
    DateTime? birthDate,
    Gender? gender,
    String? motherId,
    String? fatherId,
    double? currentWeight,
    AnimalStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? currentPastureName,
    String? currentPastureId,
    DateTime? pastureAssignedDate,
  }) {
    return Animal(
      id: id ?? this.id,
      tag: tag ?? this.tag,
      name: name ?? this.name,
      type: type ?? this.type,
      breed: breed ?? this.breed,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      motherId: motherId ?? this.motherId,
      fatherId: fatherId ?? this.fatherId,
      currentWeight: currentWeight ?? this.currentWeight,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      currentPastureName: currentPastureName ?? this.currentPastureName,
      currentPastureId: currentPastureId ?? this.currentPastureId,
      pastureAssignedDate: pastureAssignedDate ?? this.pastureAssignedDate,
    );
  }
}

enum AnimalType {
  cow('vaca'),
  bull('toro'),
  calf('ternero'),
  heifer('ternera');

  const AnimalType(this.value);
  final String value;

  static AnimalType fromString(String value) {
    return AnimalType.values.firstWhere((type) => type.value == value);
  }
}

enum Gender {
  male('macho'),
  female('hembra');

  const Gender(this.value);
  final String value;

  static Gender fromString(String value) {
    return Gender.values.firstWhere((gender) => gender.value == value);
  }
}

enum AnimalStatus {
  active('activo'),
  sold('vendido'),
  dead('muerto'),
  sick('enfermo');

  const AnimalStatus(this.value);
  final String value;

  static AnimalStatus fromString(String value) {
    return AnimalStatus.values.firstWhere((status) => status.value == value);
  }
}
