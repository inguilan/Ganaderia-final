class AnimalPastureAssignment {
  final String id;
  final String animalId;
  final String pastureId;
  final DateTime assignedDate;
  final DateTime? removedDate;
  final bool isCurrent;
  final String? notes;
  final DateTime createdAt;

  // Datos adicionales para la UI
  final String? animalTag;
  final String? animalName;
  final String? pastureName;

  AnimalPastureAssignment({
    required this.id,
    required this.animalId,
    required this.pastureId,
    required this.assignedDate,
    this.removedDate,
    this.isCurrent = true,
    this.notes,
    required this.createdAt,
    this.animalTag,
    this.animalName,
    this.pastureName,
  });

  // Duración de la asignación
  Duration get duration {
    final endDate = removedDate ?? DateTime.now();
    return endDate.difference(assignedDate);
  }

  // Duración en formato legible
  String get durationString {
    final days = duration.inDays;
    if (days == 0) return 'Menos de 1 día';
    if (days == 1) return '1 día';
    if (days < 30) return '$days días';
    if (days < 365) return '${(days / 30).round()} meses';
    return '${(days / 365).round()} años';
  }

  // Verifica si la asignación está activa
  bool get isActive => isCurrent && removedDate == null;

  AnimalPastureAssignment copyWith({
    String? id,
    String? animalId,
    String? pastureId,
    DateTime? assignedDate,
    DateTime? removedDate,
    bool? isCurrent,
    String? notes,
    DateTime? createdAt,
    String? animalTag,
    String? animalName,
    String? pastureName,
  }) {
    return AnimalPastureAssignment(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      pastureId: pastureId ?? this.pastureId,
      assignedDate: assignedDate ?? this.assignedDate,
      removedDate: removedDate ?? this.removedDate,
      isCurrent: isCurrent ?? this.isCurrent,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      animalTag: animalTag ?? this.animalTag,
      animalName: animalName ?? this.animalName,
      pastureName: pastureName ?? this.pastureName,
    );
  }
}
