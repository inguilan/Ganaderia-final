import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../domain/entities/animal_pasture_assignment.dart';
import '../../domain/entities/pasture.dart';
import '../../domain/repositories/pasture_repository.dart';
import '../models/pasture_model.dart';

class PastureRepositoryImpl implements PastureRepository {
  final SupabaseClient _client = SupabaseConfig.client;
  static const String _tableName = 'pastures';
  static const String _assignmentsTable = 'animal_pasture_assignments';

  @override
  Future<List<Pasture>> getAllPastures() async {
    try {
      // Obtener potreros con conteo de animales
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animal_count:animal_pasture_assignments(count)
          ''')
          .eq('user_id', userId)
          .order('name', ascending: true);

      return response.map<Pasture>((json) {
        final pastureData = Map<String, dynamic>.from(json);
        pastureData['current_animals_count'] =
            json['animal_count']?[0]?['count'] ?? 0;
        return PastureModel.fromJson(pastureData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener los potreros: $e');
    }
  }

  @override
  Future<Pasture> getPastureById(String id) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animal_count:animal_pasture_assignments(count)
          ''')
          .eq('id', id)
          .eq('user_id', userId)
          .single();

      final pastureData = Map<String, dynamic>.from(response);
      pastureData['current_animals_count'] =
          response['animal_count']?[0]?['count'] ?? 0;
      return PastureModel.fromJson(pastureData).toEntity();
    } catch (e) {
      throw Exception('Error al obtener el potrero por ID: $e');
    }
  }

  @override
  Future<List<Pasture>> getPasturesByStatus(PastureStatus status) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animal_count:animal_pasture_assignments(count)
          ''')
          .eq('status', status.value)
          .eq('user_id', userId)
          .order('name', ascending: true);

      return response.map<Pasture>((json) {
        final pastureData = Map<String, dynamic>.from(json);
        pastureData['current_animals_count'] =
            json['animal_count']?[0]?['count'] ?? 0;
        return PastureModel.fromJson(pastureData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener potreros por estado: $e');
    }
  }

  @override
  Future<void> addPasture(Pasture pasture) async {
    try {
      final pastureModel = PastureModel.fromEntity(pasture);
      await _client.from(_tableName).insert(pastureModel.toJsonForInsert());
    } catch (e) {
      throw Exception('Error al agregar el potrero: $e');
    }
  }

  @override
  Future<void> updatePasture(Pasture pasture) async {
    try {
      final pastureModel = PastureModel.fromEntity(pasture);
      await _client
          .from(_tableName)
          .update(pastureModel.toJson())
          .eq('id', pasture.id);
    } catch (e) {
      throw Exception('Error al actualizar el potrero: $e');
    }
  }

  @override
  Future<void> deletePasture(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar el potrero: $e');
    }
  }

  @override
  Future<void> assignAnimalToPasture(
    String animalId,
    String pastureId, {
    String? notes,
  }) async {
    try {
      // Primero remover cualquier asignación actual
      await _client
          .from(_assignmentsTable)
          .update({
            'is_current': false,
            'removed_date': DateTime.now().toIso8601String().split('T')[0],
          })
          .eq('animal_id', animalId)
          .eq('is_current', true);

      // Crear nueva asignación
      await _client.from(_assignmentsTable).insert({
        'animal_id': animalId,
        'pasture_id': pastureId,
        'assigned_date': DateTime.now().toIso8601String().split('T')[0],
        'is_current': true,
        'notes': notes,
      });
    } catch (e) {
      throw Exception('Error al asignar animal al potrero: $e');
    }
  }

  @override
  Future<void> removeAnimalFromPasture(String animalId, {String? notes}) async {
    try {
      await _client
          .from(_assignmentsTable)
          .update({
            'is_current': false,
            'removed_date': DateTime.now().toIso8601String().split('T')[0],
            'notes': notes,
          })
          .eq('animal_id', animalId)
          .eq('is_current', true);
    } catch (e) {
      throw Exception('Error al remover animal del potrero: $e');
    }
  }

  @override
  Future<List<AnimalPastureAssignment>> getPastureAssignments(
    String pastureId,
  ) async {
    try {
      final response = await _client
          .from(_assignmentsTable)
          .select('''
            *,
            animals!inner(tag, name),
            pastures!inner(name)
          ''')
          .eq('pasture_id', pastureId)
          .eq('is_current', true)
          .order('assigned_date', ascending: false);

      return response.map<AnimalPastureAssignment>((json) {
        return AnimalPastureAssignment(
          id: json['id'],
          animalId: json['animal_id'],
          pastureId: json['pasture_id'],
          assignedDate: DateTime.parse(json['assigned_date']),
          removedDate: json['removed_date'] != null
              ? DateTime.parse(json['removed_date'])
              : null,
          isCurrent: json['is_current'] ?? false,
          notes: json['notes'],
          createdAt: DateTime.parse(json['created_at']),
          animalTag: json['animals']['tag'],
          animalName: json['animals']['name'],
          pastureName: json['pastures']['name'],
        );
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener asignaciones del potrero: $e');
    }
  }

  @override
  Future<AnimalPastureAssignment?> getCurrentAnimalAssignment(
    String animalId,
  ) async {
    try {
      final response = await _client
          .from(_assignmentsTable)
          .select('''
            *,
            animals!inner(tag, name),
            pastures!inner(name)
          ''')
          .eq('animal_id', animalId)
          .eq('is_current', true)
          .maybeSingle();

      if (response == null) return null;

      return AnimalPastureAssignment(
        id: response['id'],
        animalId: response['animal_id'],
        pastureId: response['pasture_id'],
        assignedDate: DateTime.parse(response['assigned_date']),
        removedDate: response['removed_date'] != null
            ? DateTime.parse(response['removed_date'])
            : null,
        isCurrent: response['is_current'] ?? false,
        notes: response['notes'],
        createdAt: DateTime.parse(response['created_at']),
        animalTag: response['animals']['tag'],
        animalName: response['animals']['name'],
        pastureName: response['pastures']['name'],
      );
    } catch (e) {
      throw Exception('Error al obtener asignación actual del animal: $e');
    }
  }

  @override
  Future<List<AnimalPastureAssignment>> getAssignmentHistory(
    String animalId,
  ) async {
    try {
      final response = await _client
          .from(_assignmentsTable)
          .select('''
            *,
            animals!inner(tag, name),
            pastures!inner(name)
          ''')
          .eq('animal_id', animalId)
          .order('assigned_date', ascending: false);

      return response.map<AnimalPastureAssignment>((json) {
        return AnimalPastureAssignment(
          id: json['id'],
          animalId: json['animal_id'],
          pastureId: json['pasture_id'],
          assignedDate: DateTime.parse(json['assigned_date']),
          removedDate: json['removed_date'] != null
              ? DateTime.parse(json['removed_date'])
              : null,
          isCurrent: json['is_current'] ?? false,
          notes: json['notes'],
          createdAt: DateTime.parse(json['created_at']),
          animalTag: json['animals']['tag'],
          animalName: json['animals']['name'],
          pastureName: json['pastures']['name'],
        );
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener historial de asignaciones: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getPastureStatistics() async {
    try {
      final response = await _client.from('farm_statistics').select().single();

      return response;
    } catch (e) {
      throw Exception('Error al obtener estadísticas de potreros: $e');
    }
  }
}
