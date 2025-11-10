import 'dart:math';
import '../../../domain/entities/ai/prediction.dart';
import '../../../domain/entities/production_record.dart';
import '../../../domain/entities/animal.dart';

class PredictionService {
  // Predicción de producción lechera basada en datos históricos
  static MilkPrediction predictMilkProduction(
    Animal animal,
    List<ProductionRecord> milkRecords,
  ) {
    if (milkRecords.isEmpty) {
      return MilkPrediction(
        animalId: animal.id,
        predictedLiters: 0.0,
        confidence: 0.1,
        nextWeekPrediction: List.filled(7, 0.0),
        trend: 'stable',
        factors: ['Sin datos históricos'],
      );
    }

    // Filtrar solo registros de leche y ordenar por fecha
    final milkData = milkRecords
        .where((record) => record.recordType.toString().contains('milk') && record.milkLiters != null)
        .toList()
      ..sort((a, b) => a.recordDate.compareTo(b.recordDate));

    if (milkData.isEmpty) {
      return MilkPrediction(
        animalId: animal.id,
        predictedLiters: 0.0,
        confidence: 0.1,
        nextWeekPrediction: List.filled(7, 0.0),
        trend: 'stable',
        factors: ['Sin registros de producción lechera'],
      );
    }

    // Calcular estadísticas básicas
    final recentRecords = milkData.length > 30 ? milkData.sublist(milkData.length - 30) : milkData;
    final avgProduction = recentRecords.map((r) => r.milkLiters!).reduce((a, b) => a + b) / recentRecords.length;
    
    // Calcular tendencia (comparar últimos 7 días vs anteriores 7 días)
    String trend = 'stable';
    double trendFactor = 1.0;
    
    if (milkData.length >= 14) {
      final recent7 = milkData.sublist(milkData.length - 7);
      final previous7 = milkData.sublist(milkData.length - 14, milkData.length - 7);
      
      final recentAvg = recent7.map((r) => r.milkLiters!).reduce((a, b) => a + b) / 7;
      final previousAvg = previous7.map((r) => r.milkLiters!).reduce((a, b) => a + b) / 7;
      
      final change = (recentAvg - previousAvg) / previousAvg;
      
      if (change > 0.05) {
        trend = 'increasing';
        trendFactor = 1.05;
      } else if (change < -0.05) {
        trend = 'decreasing';
        trendFactor = 0.95;
      }
    }

    // Factores que influyen en la predicción
    List<String> factors = [];
    double seasonalFactor = _getSeasonalFactor(DateTime.now());
    double breedFactor = _getBreedFactor(animal.breed);
    double ageFactor = _getAgeFactor(animal.birthDate);

    if (seasonalFactor > 1.0) factors.add('Temporada favorable');
    if (seasonalFactor < 1.0) factors.add('Temporada menos favorable');
    if (breedFactor > 1.0) factors.add('Raza de alta producción');
    if (ageFactor > 1.0) factors.add('Edad óptima');
    if (trend == 'increasing') factors.add('Tendencia creciente');
    if (trend == 'decreasing') factors.add('Tendencia decreciente');

    // Predicción para mañana
    final predictedLiters = avgProduction * seasonalFactor * breedFactor * ageFactor * trendFactor;
    
    // Predicción para próxima semana
    final nextWeekPrediction = List.generate(7, (index) {
      final dayFactor = _getDayOfWeekFactor(DateTime.now().add(Duration(days: index + 1)).weekday);
      return predictedLiters * dayFactor * (0.95 + Random().nextDouble() * 0.1); // Variación aleatoria pequeña
    });

    // Calcular confianza basada en cantidad de datos y consistencia
    double confidence = _calculateConfidence(milkData.length, recentRecords);

    return MilkPrediction(
      animalId: animal.id,
      predictedLiters: double.parse(predictedLiters.toStringAsFixed(2)),
      confidence: double.parse(confidence.toStringAsFixed(2)),
      nextWeekPrediction: nextWeekPrediction.map((l) => double.parse(l.toStringAsFixed(2))).toList(),
      trend: trend,
      factors: factors,
    );
  }

  // Predicción de peso basada en registros históricos
  static WeightPrediction predictWeight(
    Animal animal,
    List<ProductionRecord> weightRecords,
    {int daysAhead = 30}
  ) {
    final weightData = weightRecords
        .where((record) => record.recordType.toString().contains('weight') && record.weightKg != null)
        .toList()
      ..sort((a, b) => a.recordDate.compareTo(b.recordDate));

    if (weightData.length < 2) {
      return WeightPrediction(
        animalId: animal.id,
        predictedWeight: animal.currentWeight ?? 0.0,
        confidence: 0.1,
        growthRate: 0.0,
        targetDate: DateTime.now().add(Duration(days: daysAhead)),
      );
    }

    // Calcular tasa de crecimiento promedio
    final weights = weightData.map((r) => r.weightKg!).toList();
    final dates = weightData.map((r) => r.recordDate).toList();
    
    double totalGrowth = weights.last - weights.first;
    int totalDays = dates.last.difference(dates.first).inDays;
    double growthRate = totalDays > 0 ? totalGrowth / totalDays : 0.0;

    // Aplicar factores de edad y raza
    double ageFactor = _getAgeFactor(animal.birthDate);
    double breedGrowthFactor = _getBreedGrowthFactor(animal.breed);
    
    growthRate *= ageFactor * breedGrowthFactor;

    // Predicción
    double currentWeight = animal.currentWeight ?? weights.last;
    double predictedWeight = currentWeight + (growthRate * daysAhead);
    
    // Confianza basada en consistencia de datos
    double confidence = _calculateWeightConfidence(weights, growthRate);

    return WeightPrediction(
      animalId: animal.id,
      predictedWeight: double.parse(predictedWeight.toStringAsFixed(2)),
      confidence: double.parse(confidence.toStringAsFixed(2)),
      growthRate: double.parse(growthRate.toStringAsFixed(3)),
      targetDate: DateTime.now().add(Duration(days: daysAhead)),
    );
  }

  // Factores estacionales (simplificado)
  static double _getSeasonalFactor(DateTime date) {
    int month = date.month;
    // Primavera/Verano: mayor producción
    if (month >= 9 && month <= 3) return 1.1;
    // Otoño/Invierno: menor producción
    return 0.9;
  }

  // Factor por raza (simplificado)
  static double _getBreedFactor(String? breed) {
    if (breed == null) return 1.0;
    final breedLower = breed.toLowerCase();
    
    if (breedLower.contains('holstein')) return 1.2;
    if (breedLower.contains('jersey')) return 1.1;
    if (breedLower.contains('angus')) return 0.8; // Carne, no leche
    if (breedLower.contains('brahman')) return 0.7;
    
    return 1.0; // Raza desconocida
  }

  // Factor por edad
  static double _getAgeFactor(DateTime? birthDate) {
    if (birthDate == null) return 1.0;
    
    try {
      final age = DateTime.now().difference(birthDate).inDays ~/ 365;
      
      // Curva de producción por edad (simplificada)
      if (age < 2) return 0.7; // Muy joven
      if (age >= 2 && age <= 5) return 1.1; // Edad óptima
      if (age > 5 && age <= 8) return 1.0; // Buena edad
      if (age > 8) return 0.8; // Mayor edad
      
      return 1.0;
    } catch (e) {
      return 1.0;
    }
  }

  // Factor por día de la semana
  static double _getDayOfWeekFactor(int weekday) {
    // Lunes=1, Domingo=7
    // Generalmente la producción es más estable entre semana
    if (weekday >= 1 && weekday <= 5) return 1.0;
    return 0.95; // Fines de semana ligeramente menor
  }

  // Factor de crecimiento por raza
  static double _getBreedGrowthFactor(String? breed) {
    if (breed == null) return 1.0;
    final breedLower = breed.toLowerCase();
    
    if (breedLower.contains('angus')) return 1.2;
    if (breedLower.contains('brahman')) return 1.1;
    if (breedLower.contains('holstein')) return 1.0;
    if (breedLower.contains('jersey')) return 0.9;
    
    return 1.0;
  }

  // Calcular confianza de predicción lechera
  static double _calculateConfidence(int dataPoints, List<ProductionRecord> recentData) {
    double baseConfidence = 0.3;
    
    // Más datos = más confianza
    if (dataPoints > 50) baseConfidence = 0.9;
    else if (dataPoints > 20) baseConfidence = 0.7;
    else if (dataPoints > 10) baseConfidence = 0.5;
    
    // Consistencia de datos recientes
    if (recentData.length > 5) {
      final values = recentData.map((r) => r.milkLiters!).toList();
      final avg = values.reduce((a, b) => a + b) / values.length;
      final variance = values.map((v) => pow(v - avg, 2)).reduce((a, b) => a + b) / values.length;
      final coefficient = sqrt(variance) / avg;
      
      // Menor variación = mayor confianza
      if (coefficient < 0.2) baseConfidence += 0.1;
      else if (coefficient > 0.5) baseConfidence -= 0.1;
    }
    
    return baseConfidence.clamp(0.1, 0.95);
  }

  // Calcular confianza de predicción de peso
  static double _calculateWeightConfidence(List<double> weights, double growthRate) {
    if (weights.length < 3) return 0.3;
    
    // Verificar tendencia consistente
    bool consistentGrowth = true;
    for (int i = 1; i < weights.length; i++) {
      if (weights[i] < weights[i-1]) {
        consistentGrowth = false;
        break;
      }
    }
    
    double baseConfidence = consistentGrowth ? 0.8 : 0.5;
    
    // Tasa de crecimiento razonable
    if (growthRate > 2.0 || growthRate < 0.1) baseConfidence -= 0.2;
    
    return baseConfidence.clamp(0.1, 0.95);
  }
}
