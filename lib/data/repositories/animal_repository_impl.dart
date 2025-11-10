import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../domain/entities/animal.dart';
import '../../domain/repositories/animal_repository.dart';
import '../models/animal_model.dart';

class AnimalRepositoryImpl implements AnimalRepository {
  final SupabaseClient _client = SupabaseConfig.client;
  static const String _tableName = 'animals';
  static const String _viewName = 'animals_with_pasture';

  @override
  Future<List<Animal>> getAllAnimals() async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al obtener los animales: $e');
    }
  }

  @override
  Future<Animal> getAnimalById(String id) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .eq('id', id)
          .eq('user_id', userId)
          .single();

      return AnimalModel.fromJson(response).toEntity();
    } catch (e) {
      throw Exception('Error al obtener el animal por ID: $e');
    }
  }

  @override
  Future<List<Animal>> getAnimalsByType(AnimalType type) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .eq('type', type.value)
          .eq('user_id', userId)
          .order('tag', ascending: true);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al obtener animales por tipo: $e');
    }
  }

  @override
  Future<List<Animal>> getAnimalsByStatus(AnimalStatus status) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .eq('status', status.value)
          .eq('user_id', userId)
          .order('tag', ascending: true);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al obtener animales por estado: $e');
    }
  }

  @override
  Future<List<Animal>> getAnimalsByPasture(String pastureId) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .eq('current_pasture_id', pastureId)
          .eq('user_id', userId)
          .order('tag', ascending: true);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al obtener animales por potrero: $e');
    }
  }

  @override
  Future<List<Animal>> getAnimalsWithoutPasture() async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .isFilter('current_pasture_id', null)
          .eq('status', 'activo')
          .eq('user_id', userId)
          .order('tag', ascending: true);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al obtener animales sin potrero: $e');
    }
  }

  @override
  Future<void> addAnimal(Animal animal) async {
    try {
      final animalModel = AnimalModel.fromEntity(animal);
      await _client.from(_tableName).insert(animalModel.toJsonForInsert());
    } catch (e) {
      throw Exception('Error al agregar el animal: $e');
    }
  }

  @override
  Future<void> updateAnimal(Animal animal) async {
    try {
      final animalModel = AnimalModel.fromEntity(animal);
      await _client
          .from(_tableName)
          .update(animalModel.toJson())
          .eq('id', animal.id);
    } catch (e) {
      throw Exception('Error al actualizar el animal: $e');
    }
  }

  @override
  Future<void> deleteAnimal(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar el animal: $e');
    }
  }

  @override
  Future<List<Animal>> searchAnimals(String query) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_viewName)
          .select()
          .or('tag.ilike.%$query%,name.ilike.%$query%,breed.ilike.%$query%')
          .eq('user_id', userId)
          .order('tag', ascending: true);

      return response
          .map<Animal>((json) => AnimalModel.fromJson(json).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Error al buscar animales: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getAnimalStatistics() async {
    try {
      final response = await _client.from('farm_statistics').select().single();

      return response;
    } catch (e) {
      throw Exception('Error al obtener estadísticas de animales: $e');
    }
  }
}
