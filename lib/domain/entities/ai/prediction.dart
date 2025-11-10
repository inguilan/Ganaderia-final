class Prediction {
  final String id;
  final String animalId;
  final String predictionType;
  final Map<String, dynamic> predictionData;
  final double confidence;
  final DateTime createdAt;
  final DateTime? validUntil;

  Prediction({
    required this.id,
    required this.animalId,
    required this.predictionType,
    required this.predictionData,
    required this.confidence,
    required this.createdAt,
    this.validUntil,
  });
}

class MilkPrediction {
  final String animalId;
  final double predictedLiters;
  final double confidence;
  final List<double> nextWeekPrediction;
  final String trend; // 'increasing', 'decreasing', 'stable'
  final List<String> factors; // Factores que influyen en la predicción
  
  MilkPrediction({
    required this.animalId,
    required this.predictedLiters,
    required this.confidence,
    required this.nextWeekPrediction,
    required this.trend,
    required this.factors,
  });
}

class WeightPrediction {
  final String animalId;
  final double predictedWeight;
  final double confidence;
  final double growthRate; // kg por día
  final DateTime targetDate;
  
  WeightPrediction({
    required this.animalId,
    required this.predictedWeight,
    required this.confidence,
    required this.growthRate,
    required this.targetDate,
  });
}
