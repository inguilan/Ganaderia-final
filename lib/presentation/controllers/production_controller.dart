import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../data/repositories/production_repository_impl.dart';
import '../../domain/entities/production_record.dart';
import '../../domain/repositories/production_repository.dart';
import 'ai/ai_controller.dart';

class ProductionController extends GetxController {
  final ProductionRepository _repository = ProductionRepositoryImpl();

  // Observable variables
  final RxList<ProductionRecord> records = <ProductionRecord>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<ProductionType?> selectedType = Rx<ProductionType?>(null);
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final RxMap<String, dynamic> milkStatistics = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> weightStatistics = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> dailyMilkProduction =
      <Map<String, dynamic>>[].obs;

  // Getters for filtered records
  List<ProductionRecord> get filteredRecords {
    var filtered = records.where((record) {
      final matchesType =
          selectedType.value == null || record.recordType == selectedType.value;
      final matchesDate =
          selectedDate.value == null ||
          record.recordDate.year == selectedDate.value!.year &&
              record.recordDate.month == selectedDate.value!.month &&
              record.recordDate.day == selectedDate.value!.day;

      return matchesType && matchesDate;
    }).toList();

    return filtered;
  }

  List<ProductionRecord> get milkRecords =>
      records.where((r) => r.recordType == ProductionType.milk).toList();
  List<ProductionRecord> get weightRecords =>
      records.where((r) => r.recordType == ProductionType.weight).toList();
  List<ProductionRecord> get todayRecords => records.where((r) {
    final today = DateTime.now();
    return r.recordDate.year == today.year &&
        r.recordDate.month == today.month &&
        r.recordDate.day == today.day;
  }).toList();

  double get todayMilkTotal => todayRecords
      .where((r) => r.recordType == ProductionType.milk)
      .fold(0.0, (sum, record) => sum + (record.milkLiters ?? 0));

  @override
  void onInit() {
    super.onInit();
    loadRecords();
    loadStatistics();
    loadDailyMilkProduction();
  }

  Future<void> loadRecords() async {
    try {
      isLoading(true);
      final result = await _repository.getAllRecords();
      records.value = result;
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadTodayRecords() async {
    try {
      final result = await _repository.getTodayRecords();
      records.value = result;
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> loadStatistics() async {
    try {
      final milkStats = await _repository.getMilkProductionStatistics();
      final weightStats = await _repository.getWeightStatistics();

      milkStatistics.value = milkStats;
      weightStatistics.value = weightStats;
    } catch (e) {
      print('Error loading production statistics: $e');
    }
  }

  Future<void> loadDailyMilkProduction({int days = 30}) async {
    try {
      final result = await _repository.getDailyMilkProduction(days);
      dailyMilkProduction.value = result;
    } catch (e) {
      print('Error loading daily milk production: $e');
    }
  }

  Future<void> addRecord(ProductionRecord record) async {
    try {
      isLoading(true);
      await _repository.addRecord(record);
      await loadRecords();
      await loadStatistics();
      await loadDailyMilkProduction();

      // Actualizar predicciones de IA automáticamente
      try {
        final aiController = Get.find<AIController>();
        if (record.animalId.isNotEmpty) {
          await aiController.generatePredictionsForAnimal(record.animalId);
          await aiController.generateRecommendationsForAnimal(record.animalId);

          // Mostrar notificación de actualización de IA
          Get.snackbar(
            'IA Actualizada',
            'Se han generado nuevas predicciones y recomendaciones',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.info.withOpacity(0.1),
            colorText: AppColors.info,
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.all(8),
          );
        }
      } catch (e) {
        print('Error updating AI predictions: $e');
        // No mostrar error al usuario, es funcionalidad secundaria
      }

      Get.snackbar(
        'Éxito',
        '${record.recordType == ProductionType.milk ? 'Registro de leche' : 'Registro de peso'} agregado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateRecord(ProductionRecord record) async {
    try {
      isLoading(true);
      await _repository.updateRecord(record);
      await loadRecords();
      await loadStatistics();
      await loadDailyMilkProduction();
      // Get.back(); // Removido - se maneja en la página
      Get.snackbar(
        'Éxito',
        'Registro actualizado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteRecord(String id) async {
    try {
      isLoading(true);
      await _repository.deleteRecord(id);
      await loadRecords();
      await loadStatistics();
      await loadDailyMilkProduction();
      Get.snackbar(
        'Éxito',
        'Registro eliminado correctamente',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<List<ProductionRecord>> getRecordsByAnimal(String animalId) async {
    try {
      return await _repository.getRecordsByAnimal(animalId);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return [];
    }
  }

  Future<List<ProductionRecord>> getRecordsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _repository.getRecordsByDateRange(startDate, endDate);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return [];
    }
  }

  Future<Map<String, dynamic>> getAnimalProductionSummary(
    String animalId,
  ) async {
    try {
      return await _repository.getAnimalProductionSummary(animalId);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return {};
    }
  }

  Future<double> getTotalMilkProduction(DateTime date) async {
    try {
      return await _repository.getTotalMilkProduction(date);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return 0.0;
    }
  }

  Future<List<Map<String, dynamic>>> getWeightHistory(String animalId) async {
    try {
      return await _repository.getWeightHistory(animalId);
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return [];
    }
  }

  void setSelectedType(ProductionType? type) {
    selectedType.value = type;
  }

  void setSelectedDate(DateTime? date) {
    selectedDate.value = date;
  }

  void clearFilters() {
    selectedType.value = null;
    selectedDate.value = null;
  }

  Future<void> refreshRecords() async {
    await loadRecords();
    await loadStatistics();
    await loadDailyMilkProduction();
  }
}
