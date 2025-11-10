import '../entities/production_record.dart';

abstract class ProductionRepository {
  Future<List<ProductionRecord>> getAllRecords();
  Future<ProductionRecord> getRecordById(String id);
  Future<List<ProductionRecord>> getRecordsByAnimal(String animalId);
  Future<List<ProductionRecord>> getRecordsByType(ProductionType type);
  Future<List<ProductionRecord>> getRecordsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
  Future<List<ProductionRecord>> getTodayRecords();
  Future<void> addRecord(ProductionRecord record);
  Future<void> updateRecord(ProductionRecord record);
  Future<void> deleteRecord(String id);

  // Estadísticas específicas
  Future<Map<String, dynamic>> getMilkProductionStatistics();
  Future<Map<String, dynamic>> getWeightStatistics();
  Future<Map<String, dynamic>> getAnimalProductionSummary(String animalId);
  Future<double> getTotalMilkProduction(DateTime date);
  Future<List<Map<String, dynamic>>> getDailyMilkProduction(int days);
  Future<List<Map<String, dynamic>>> getWeightHistory(String animalId);
}
