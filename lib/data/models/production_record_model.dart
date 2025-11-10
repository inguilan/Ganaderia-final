import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/production_record.dart';

class ProductionRecordModel {
  final String id;
  final String animalId;
  final String recordDate;
  final String recordType;
  final double? weightKg;
  final double? milkLiters;
  final String? milkSession;
  final String? notes;
  final String? recordedBy;
  final String createdAt;
  final String? userId;
  final String? animalTag;
  final String? animalName;

  ProductionRecordModel({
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
    this.userId,
    this.animalTag,
    this.animalName,
  });

  factory ProductionRecordModel.fromJson(Map<String, dynamic> json) {
    return ProductionRecordModel(
      id: json['id'],
      animalId: json['animal_id'],
      recordDate: json['record_date'],
      recordType: json['record_type'],
      weightKg: json['weight_kg']?.toDouble(),
      milkLiters: json['milk_liters']?.toDouble(),
      milkSession: json['milk_session'],
      notes: json['notes'],
      recordedBy: json['recorded_by'],
      createdAt: json['created_at'],
      userId: json['user_id'],
      animalTag: json['animal_tag'],
      animalName: json['animal_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal_id': animalId,
      'record_date': recordDate,
      'record_type': recordType,
      'weight_kg': weightKg,
      'milk_liters': milkLiters,
      'milk_session': milkSession,
      'notes': notes,
      'recorded_by': recordedBy,
      'created_at': createdAt,
      'user_id': userId ?? Supabase.instance.client.auth.currentUser?.id,
    };
  }

  Map<String, dynamic> toJsonForInsert() {
    final json = toJson();
    json.remove('id');
    json.remove('created_at');
    return json;
  }

  ProductionRecord toEntity() {
    return ProductionRecord(
      id: id,
      animalId: animalId,
      recordDate: DateTime.parse(recordDate),
      recordType: ProductionType.fromString(recordType),
      weightKg: weightKg,
      milkLiters: milkLiters,
      milkSession: milkSession != null
          ? MilkingSession.fromString(milkSession!)
          : null,
      notes: notes,
      recordedBy: recordedBy,
      createdAt: DateTime.parse(createdAt),
      animalTag: animalTag,
      animalName: animalName,
    );
  }

  static ProductionRecordModel fromEntity(ProductionRecord entity) {
    return ProductionRecordModel(
      id: entity.id,
      animalId: entity.animalId,
      recordDate: entity.recordDate.toIso8601String().split('T')[0],
      recordType: entity.recordType.value,
      weightKg: entity.weightKg,
      milkLiters: entity.milkLiters,
      milkSession: entity.milkSession?.value,
      notes: entity.notes,
      recordedBy: entity.recordedBy,
      createdAt: entity.createdAt.toIso8601String(),
      animalTag: entity.animalTag,
      animalName: entity.animalName,
    );
  }
}
