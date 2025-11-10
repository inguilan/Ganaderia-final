import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/pasture.dart';

class PastureModel {
  final String id;
  final String name;
  final double? areaHectares;
  final String? grassType;
  final int? capacity;
  final String status;
  final String? location;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? userId;
  final int currentAnimalsCount;

  PastureModel({
    required this.id,
    required this.name,
    this.areaHectares,
    this.grassType,
    this.capacity,
    required this.status,
    this.location,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.currentAnimalsCount = 0,
  });

  factory PastureModel.fromJson(Map<String, dynamic> json) {
    return PastureModel(
      id: json['id'],
      name: json['name'],
      areaHectares: json['area_hectares']?.toDouble(),
      grassType: json['grass_type'],
      capacity: json['capacity'],
      status: json['status'] ?? 'disponible',
      location: json['location'],
      notes: json['notes'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      userId: json['user_id'],
      currentAnimalsCount: json['current_animals_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'area_hectares': areaHectares,
      'grass_type': grassType,
      'capacity': capacity,
      'status': status,
      'location': location,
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

  Pasture toEntity() {
    return Pasture(
      id: id,
      name: name,
      areaHectares: areaHectares,
      grassType: grassType,
      capacity: capacity,
      status: PastureStatus.fromString(status),
      location: location,
      notes: notes,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      currentAnimalsCount: currentAnimalsCount,
    );
  }

  static PastureModel fromEntity(Pasture entity) {
    return PastureModel(
      id: entity.id,
      name: entity.name,
      areaHectares: entity.areaHectares,
      grassType: entity.grassType,
      capacity: entity.capacity,
      status: entity.status.value,
      location: entity.location,
      notes: entity.notes,
      createdAt: entity.createdAt.toIso8601String(),
      updatedAt: entity.updatedAt.toIso8601String(),
      currentAnimalsCount: entity.currentAnimalsCount,
    );
  }
}
