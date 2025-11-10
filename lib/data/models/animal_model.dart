import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/animal.dart';

class AnimalModel {
  final String id;
  final String tag;
  final String? name;
  final String type;
  final String? breed;
  final String? birthDate;
  final String gender;
  final String? motherId;
  final String? fatherId;
  final double? currentWeight;
  final String status;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? userId;
  final String? currentPastureName;
  final String? currentPastureId;
  final String? pastureAssignedDate;

  AnimalModel({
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
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.currentPastureName,
    this.currentPastureId,
    this.pastureAssignedDate,
  });

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id'],
      tag: json['tag'],
      name: json['name'],
      type: json['type'],
      breed: json['breed'],
      birthDate: json['birth_date'],
      gender: json['gender'],
      motherId: json['mother_id'],
      fatherId: json['father_id'],
      currentWeight: json['current_weight']?.toDouble(),
      status: json['status'] ?? 'activo',
      notes: json['notes'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      userId: json['user_id'],
      currentPastureName: json['current_pasture_name'],
      currentPastureId: json['current_pasture_id'],
      pastureAssignedDate: json['pasture_assigned_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tag': tag,
      'name': name,
      'type': type,
      'breed': breed,
      'birth_date': birthDate,
      'gender': gender,
      'mother_id': motherId,
      'father_id': fatherId,
      'current_weight': currentWeight,
      'status': status,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user_id': userId ?? Supabase.instance.client.auth.currentUser?.id,
    };
  }

  Map<String, dynamic> toJsonForInsert() {
    final json = toJson();
    json.remove('id');
    json.remove('created_at');
    json.remove('updated_at');
    return json;
  }

  Animal toEntity() {
    return Animal(
      id: id,
      tag: tag,
      name: name,
      type: AnimalType.fromString(type),
      breed: breed,
      birthDate: birthDate != null ? DateTime.parse(birthDate!) : null,
      gender: Gender.fromString(gender),
      motherId: motherId,
      fatherId: fatherId,
      currentWeight: currentWeight,
      status: AnimalStatus.fromString(status),
      notes: notes,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      currentPastureName: currentPastureName,
      currentPastureId: currentPastureId,
      pastureAssignedDate: pastureAssignedDate != null
          ? DateTime.parse(pastureAssignedDate!)
          : null,
    );
  }

  static AnimalModel fromEntity(Animal entity) {
    return AnimalModel(
      id: entity.id,
      tag: entity.tag,
      name: entity.name,
      type: entity.type.value,
      breed: entity.breed,
      birthDate: entity.birthDate?.toIso8601String().split('T')[0],
      gender: entity.gender.value,
      motherId: entity.motherId,
      fatherId: entity.fatherId,
      currentWeight: entity.currentWeight,
      status: entity.status.value,
      notes: entity.notes,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
    );
  }
}
