import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../domain/entities/production_record.dart';
import '../../domain/repositories/production_repository.dart';
import '../models/production_record_model.dart';

class ProductionRepositoryImpl implements ProductionRepository {
  final SupabaseClient _client = SupabaseConfig.client;
  static const String _tableName = 'production_records';

  @override
  Future<List<ProductionRecord>> getAllRecords() async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .order('created_at', ascending: false);

      return response.map<ProductionRecord>((json) {
        final recordData = Map<String, dynamic>.from(json);
        recordData['animal_tag'] = json['animals']['tag'];
        recordData['animal_name'] = json['animals']['name'];
        return ProductionRecordModel.fromJson(recordData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener registros de producción: $e');
    }
  }

  @override
  Future<ProductionRecord> getRecordById(String id) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .eq('id', id)
          .eq('user_id', userId)
          .single();

      final recordData = Map<String, dynamic>.from(response);
      recordData['animal_tag'] = response['animals']['tag'];
      recordData['animal_name'] = response['animals']['name'];
      return ProductionRecordModel.fromJson(recordData).toEntity();
    } catch (e) {
      throw Exception('Error al obtener registro por ID: $e');
    }
  }

  @override
  Future<List<ProductionRecord>> getRecordsByAnimal(String animalId) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .eq('animal_id', animalId)
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .order('created_at', ascending: false);

      return response.map<ProductionRecord>((json) {
        final recordData = Map<String, dynamic>.from(json);
        recordData['animal_tag'] = json['animals']['tag'];
        recordData['animal_name'] = json['animals']['name'];
        return ProductionRecordModel.fromJson(recordData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener registros por animal: $e');
    }
  }

  @override
  Future<List<ProductionRecord>> getRecordsByType(ProductionType type) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .eq('record_type', type.value)
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .order('created_at', ascending: false);

      return response.map<ProductionRecord>((json) {
        final recordData = Map<String, dynamic>.from(json);
        recordData['animal_tag'] = json['animals']['tag'];
        recordData['animal_name'] = json['animals']['name'];
        return ProductionRecordModel.fromJson(recordData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener registros por tipo: $e');
    }
  }

  @override
  Future<List<ProductionRecord>> getRecordsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .gte('record_date', startDate.toIso8601String().split('T')[0])
          .lte('record_date', endDate.toIso8601String().split('T')[0])
          .eq('user_id', userId)
          .order('record_date', ascending: false)
          .order('created_at', ascending: false);

      return response.map<ProductionRecord>((json) {
        final recordData = Map<String, dynamic>.from(json);
        recordData['animal_tag'] = json['animals']['tag'];
        recordData['animal_name'] = json['animals']['name'];
        return ProductionRecordModel.fromJson(recordData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener registros por rango de fechas: $e');
    }
  }

  @override
  Future<List<ProductionRecord>> getTodayRecords() async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      final userId = SupabaseConfig.client.auth.currentUser?.id;

      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await _client
          .from(_tableName)
          .select('''
            *,
            animals!inner(tag, name)
          ''')
          .eq('record_date', today)
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response.map<ProductionRecord>((json) {
        final recordData = Map<String, dynamic>.from(json);
        recordData['animal_tag'] = json['animals']['tag'];
        recordData['animal_name'] = json['animals']['name'];
        return ProductionRecordModel.fromJson(recordData).toEntity();
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener registros de hoy: $e');
    }
  }

  @override
  Future<void> addRecord(ProductionRecord record) async {
    try {
      final recordModel = ProductionRecordModel.fromEntity(record);
      await _client.from(_tableName).insert(recordModel.toJsonForInsert());
    } catch (e) {
      throw Exception('Error al agregar registro de producción: $e');
    }
  }

  @override
  Future<void> updateRecord(ProductionRecord record) async {
    try {
      final recordModel = ProductionRecordModel.fromEntity(record);
      await _client
          .from(_tableName)
          .update(recordModel.toJson())
          .eq('id', record.id);
    } catch (e) {
      throw Exception('Error al actualizar registro de producción: $e');
    }
  }

  @override
  Future<void> deleteRecord(String id) async {
    try {
      await _client.from(_tableName).delete().eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar registro de producción: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getMilkProductionStatistics() async {
    try {
      final response = await _client.from('farm_statistics').select().single();

      return response;
    } catch (e) {
      throw Exception(
        'Error al obtener estadísticas de producción de leche: $e',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getWeightStatistics() async {
    try {
      final response = await _client.from('farm_statistics').select().single();

      return response;
    } catch (e) {
      throw Exception('Error al obtener estadísticas de peso: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getAnimalProductionSummary(
    String animalId,
  ) async {
    try {
      // Obtener resumen de producción del animal
      final milkRecords = await _client
          .from(_tableName)
          .select('milk_liters')
          .eq('animal_id', animalId)
          .eq('record_type', 'leche');

      final weightRecords = await _client
          .from(_tableName)
          .select('weight_kg, record_date')
          .eq('animal_id', animalId)
          .eq('record_type', 'peso')
          .order('record_date', ascending: false)
          .limit(1);

      final totalMilk = milkRecords.fold<double>(
        0,
        (sum, record) => sum + (record['milk_liters']?.toDouble() ?? 0),
      );
      final lastWeight = weightRecords.isNotEmpty
          ? weightRecords.first['weight_kg']?.toDouble()
          : null;

      return {
        'total_milk_production': totalMilk,
        'last_weight': lastWeight,
        'milk_records_count': milkRecords.length,
        'weight_records_count': weightRecords.length,
      };
    } catch (e) {
      throw Exception('Error al obtener resumen de producción del animal: $e');
    }
  }

  @override
  Future<double> getTotalMilkProduction(DateTime date) async {
    try {
      final dateString = date.toIso8601String().split('T')[0];
      final response = await _client
          .from(_tableName)
          .select('milk_liters')
          .eq('record_type', 'leche')
          .eq('record_date', dateString);

      return response.fold<double>(
        0,
        (sum, record) => sum + (record['milk_liters']?.toDouble() ?? 0),
      );
    } catch (e) {
      throw Exception('Error al obtener producción total de leche: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getDailyMilkProduction(int days) async {
    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));

      // daily_milk_production view already filters by auth.uid(), but keep as-is for ordering
      final response = await _client
          .from('daily_milk_production')
          .select()
          .gte('record_date', startDate.toIso8601String().split('T')[0])
          .lte('record_date', endDate.toIso8601String().split('T')[0])
          .order('record_date', ascending: true);

      return response.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Error al obtener producción diaria de leche: $e');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getWeightHistory(String animalId) async {
    try {
      final response = await _client
          .from(_tableName)
          .select('weight_kg, record_date, created_at')
          .eq('animal_id', animalId)
          .eq('record_type', 'peso')
          .order('record_date', ascending: true);

      return response.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Error al obtener historial de peso: $e');
    }
  }
}
