import '../../../domain/entities/ai/recommendation.dart';
import '../../../domain/entities/animal.dart';
import '../../../domain/entities/production_record.dart';
import '../../../domain/entities/pasture.dart';
import '../../../domain/entities/ai/prediction.dart';

class RecommendationService {
  // Generar recomendaciones basadas en datos del animal y predicciones
  static List<Recommendation> generateRecommendations({
    required Animal animal,
    required List<ProductionRecord> records,
    required List<Pasture> pastures,
    MilkPrediction? milkPrediction,
    WeightPrediction? weightPrediction,
  }) {
    List<Recommendation> recommendations = [];

    // Recomendaciones de salud basadas en registros
    recommendations.addAll(_generateHealthRecommendations(animal, records));
    
    // Recomendaciones de potrero
    recommendations.addAll(_generatePastureRecommendations(animal, pastures, records));
    
    // Recomendaciones basadas en predicciones
    if (milkPrediction != null) {
      recommendations.addAll(_generateMilkProductionRecommendations(animal, milkPrediction));
    }
    
    if (weightPrediction != null) {
      recommendations.addAll(_generateWeightRecommendations(animal, weightPrediction));
    }

    // Recomendaciones nutricionales
    recommendations.addAll(_generateNutritionRecommendations(animal, records));

    // Recomendaciones reproductivas
    recommendations.addAll(_generateBreedingRecommendations(animal, records));

    return recommendations;
  }

  // Recomendaciones de salud
  static List<Recommendation> _generateHealthRecommendations(
    Animal animal, 
    List<ProductionRecord> records
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    // Verificar última vez que se registró peso
    final weightRecords = records.where((r) => 
      r.recordType.toString().contains('weight') && r.weightKg != null
    ).toList();
    
    if (weightRecords.isEmpty) {
      recommendations.add(Recommendation(
        id: 'health_weight_${animal.id}',
        title: 'Registrar peso de ${animal.tag}',
        description: 'No hay registros de peso para este animal. Es importante monitorear el peso regularmente.',
        type: RecommendationType.health,
        priority: Priority.medium,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 7)),
        actions: [
          'Pesar al animal en una báscula',
          'Registrar el peso en la aplicación',
          'Establecer un cronograma de pesaje regular'
        ],
      ));
    } else {
      final lastWeightRecord = weightRecords.last;
      final daysSinceLastWeight = now.difference(lastWeightRecord.recordDate).inDays;
      
      if (daysSinceLastWeight > 30) {
        recommendations.add(Recommendation(
          id: 'health_weight_update_${animal.id}',
          title: 'Actualizar peso de ${animal.tag}',
          description: 'Han pasado $daysSinceLastWeight días desde el último registro de peso.',
          type: RecommendationType.health,
          priority: Priority.medium,
          animalId: animal.id,
          createdAt: now,
          dueDate: now.add(const Duration(days: 3)),
          actions: [
            'Pesar al animal',
            'Comparar con peso anterior',
            'Registrar el nuevo peso'
          ],
        ));
      }

      // Verificar pérdida de peso significativa
      if (weightRecords.length >= 2) {
        final previousWeight = weightRecords[weightRecords.length - 2].weightKg!;
        final currentWeight = lastWeightRecord.weightKg!;
        final weightLoss = previousWeight - currentWeight;
        
        if (weightLoss > (previousWeight * 0.1)) { // Pérdida > 10%
          recommendations.add(Recommendation(
            id: 'health_weight_loss_${animal.id}',
            title: '⚠️ Pérdida de peso significativa en ${animal.tag}',
            description: 'El animal ha perdido ${weightLoss.toStringAsFixed(1)} kg desde el último pesaje.',
            type: RecommendationType.health,
            priority: Priority.urgent,
            animalId: animal.id,
            createdAt: now,
            dueDate: now.add(const Duration(days: 1)),
            actions: [
              'Examinar al animal en busca de signos de enfermedad',
              'Revisar la calidad y cantidad de alimento',
              'Considerar consulta veterinaria',
              'Verificar acceso a agua limpia'
            ],
          ));
        }
      }
    }

    // Verificar edad para vacunaciones
    if (animal.birthDate != null) {
      final ageInDays = now.difference(animal.birthDate!).inDays;
      
      if (ageInDays >= 60 && ageInDays <= 90) {
        recommendations.add(Recommendation(
          id: 'health_vaccination_${animal.id}',
          title: 'Vacunación de ${animal.tag}',
          description: 'El animal tiene la edad apropiada para vacunaciones importantes.',
          type: RecommendationType.health,
          priority: Priority.high,
          animalId: animal.id,
          createdAt: now,
          dueDate: now.add(const Duration(days: 14)),
          actions: [
            'Consultar calendario de vacunación',
            'Contactar al veterinario',
            'Programar cita para vacunación',
            'Registrar las vacunas aplicadas'
          ],
        ));
      }
    }

    return recommendations;
  }

  // Recomendaciones de potrero
  static List<Recommendation> _generatePastureRecommendations(
    Animal animal, 
    List<Pasture> pastures, 
    List<ProductionRecord> records
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    // Verificar si el animal está asignado a un potrero
    if (animal.currentPastureId == null) {
      recommendations.add(Recommendation(
        id: 'pasture_assign_${animal.id}',
        title: 'Asignar potrero a ${animal.tag}',
        description: 'El animal no está asignado a ningún potrero actualmente.',
        type: RecommendationType.pasture,
        priority: Priority.high,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 1)),
        actions: [
          'Seleccionar un potrero apropiado',
          'Verificar capacidad del potrero',
          'Asignar el animal al potrero',
          'Registrar la fecha de asignación'
        ],
      ));
    } else {
      // Verificar tiempo en el mismo potrero
      if (animal.pastureAssignedDate != null) {
        final daysInSamePasture = now.difference(animal.pastureAssignedDate!).inDays;
        
        if (daysInSamePasture > 45) {
          recommendations.add(Recommendation(
            id: 'pasture_rotation_${animal.id}',
            title: 'Rotación de potrero para ${animal.tag}',
            description: 'El animal lleva $daysInSamePasture días en el mismo potrero.',
            type: RecommendationType.pasture,
            priority: Priority.medium,
            animalId: animal.id,
            pastureId: animal.currentPastureId,
            createdAt: now,
            dueDate: now.add(const Duration(days: 7)),
            actions: [
              'Evaluar el estado del pasto actual',
              'Seleccionar nuevo potrero con pasto fresco',
              'Mover el animal al nuevo potrero',
              'Permitir descanso del potrero anterior'
            ],
          ));
        }
      }
    }

    return recommendations;
  }

  // Recomendaciones basadas en predicción lechera
  static List<Recommendation> _generateMilkProductionRecommendations(
    Animal animal, 
    MilkPrediction prediction
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    if (prediction.trend == 'decreasing') {
      recommendations.add(Recommendation(
        id: 'milk_declining_${animal.id}',
        title: 'Producción lechera en descenso - ${animal.tag}',
        description: 'La producción lechera muestra tendencia descendente. Predicción: ${prediction.predictedLiters.toStringAsFixed(1)}L',
        type: RecommendationType.nutrition,
        priority: Priority.high,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 3)),
        actions: [
          'Revisar la dieta del animal',
          'Verificar acceso a agua fresca',
          'Evaluar el estado de salud',
          'Considerar suplemento nutricional',
          'Revisar condiciones de ordeño'
        ],
        metadata: {
          'predicted_liters': prediction.predictedLiters,
          'confidence': prediction.confidence,
          'trend': prediction.trend,
        },
      ));
    }

    if (prediction.confidence < 0.5) {
      recommendations.add(Recommendation(
        id: 'milk_data_${animal.id}',
        title: 'Mejorar registro de producción lechera - ${animal.tag}',
        description: 'Los datos de producción son inconsistentes. Confianza: ${(prediction.confidence * 100).toStringAsFixed(0)}%',
        type: RecommendationType.general,
        priority: Priority.medium,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 7)),
        actions: [
          'Registrar producción diariamente',
          'Verificar precisión de mediciones',
          'Usar recipientes calibrados',
          'Registrar ambas sesiones de ordeño'
        ],
      ));
    }

    return recommendations;
  }

  // Recomendaciones de peso
  static List<Recommendation> _generateWeightRecommendations(
    Animal animal, 
    WeightPrediction prediction
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    if (prediction.growthRate < 0.3) { // Crecimiento menor a 0.3 kg/día
      recommendations.add(Recommendation(
        id: 'weight_slow_growth_${animal.id}',
        title: 'Crecimiento lento detectado - ${animal.tag}',
        description: 'Tasa de crecimiento: ${prediction.growthRate.toStringAsFixed(2)} kg/día. Peso proyectado: ${prediction.predictedWeight}kg',
        type: RecommendationType.nutrition,
        priority: Priority.high,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 5)),
        actions: [
          'Aumentar la cantidad de alimento',
          'Mejorar calidad nutricional',
          'Verificar salud digestiva',
          'Considerar suplementos vitamínicos',
          'Revisar parasitosis'
        ],
        metadata: {
          'growth_rate': prediction.growthRate,
          'predicted_weight': prediction.predictedWeight,
        },
      ));
    }

    return recommendations;
  }

  // Recomendaciones nutricionales
  static List<Recommendation> _generateNutritionRecommendations(
    Animal animal, 
    List<ProductionRecord> records
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    // Verificar producción lechera para recomendaciones nutricionales
    final milkRecords = records.where((r) => 
      r.recordType.toString().contains('milk') && r.milkLiters != null
    ).toList();

    if (milkRecords.isNotEmpty) {
      final avgMilk = milkRecords.map((r) => r.milkLiters!).reduce((a, b) => a + b) / milkRecords.length;
      
      if (avgMilk > 20) { // Alta producción
        recommendations.add(Recommendation(
          id: 'nutrition_high_producer_${animal.id}',
          title: 'Nutrición para alta producción - ${animal.tag}',
          description: 'Animal con alta producción lechera (${avgMilk.toStringAsFixed(1)}L promedio). Requiere nutrición especial.',
          type: RecommendationType.nutrition,
          priority: Priority.medium,
          animalId: animal.id,
          createdAt: now,
          dueDate: now.add(const Duration(days: 10)),
          actions: [
            'Aumentar concentrado proteico',
            'Asegurar minerales y vitaminas',
            'Verificar acceso a agua 24/7',
            'Considerar suplemento energético'
          ],
        ));
      }
    }

    // Recomendación estacional
    if (now.month >= 6 && now.month <= 8) { // Época seca
      recommendations.add(Recommendation(
        id: 'nutrition_dry_season_${animal.id}',
        title: 'Nutrición época seca - ${animal.tag}',
        description: 'Durante la época seca es importante complementar la alimentación.',
        type: RecommendationType.nutrition,
        priority: Priority.medium,
        animalId: animal.id,
        createdAt: now,
        dueDate: now.add(const Duration(days: 15)),
        actions: [
          'Proporcionar heno de calidad',
          'Aumentar suplemento concentrado',
          'Asegurar agua abundante',
          'Considerar suplemento mineral'
        ],
      ));
    }

    return recommendations;
  }

  // Recomendaciones reproductivas
  static List<Recommendation> _generateBreedingRecommendations(
    Animal animal, 
    List<ProductionRecord> records
  ) {
    List<Recommendation> recommendations = [];
    DateTime now = DateTime.now();

    if (animal.birthDate != null) {
      final ageInMonths = now.difference(animal.birthDate!).inDays ~/ 30;
      
      // Recomendaciones para hembras
      if (animal.gender.toString().contains('female')) {
        if (ageInMonths >= 15 && ageInMonths <= 18) {
          recommendations.add(Recommendation(
            id: 'breeding_first_service_${animal.id}',
            title: 'Primera monta/servicio - ${animal.tag}',
            description: 'El animal tiene la edad apropiada (${ageInMonths} meses) para su primer servicio.',
            type: RecommendationType.breeding,
            priority: Priority.medium,
            animalId: animal.id,
            createdAt: now,
            dueDate: now.add(const Duration(days: 30)),
            actions: [
              'Verificar peso y condición corporal',
              'Evaluar estado reproductivo',
              'Programar monta o inseminación',
              'Registrar fecha de servicio'
            ],
          ));
        }
      }
    }

    return recommendations;
  }

  // Generar insights de manejo general
  static List<ManagementInsight> generateManagementInsights({
    required List<Animal> animals,
    required List<ProductionRecord> allRecords,
    required List<Pasture> pastures,
  }) {
    List<ManagementInsight> insights = [];

    // Insight de productividad general
    final milkRecords = allRecords.where((r) => 
      r.recordType.toString().contains('milk') && r.milkLiters != null
    ).toList();

    if (milkRecords.isNotEmpty) {
      final totalMilk = milkRecords.map((r) => r.milkLiters!).reduce((a, b) => a + b);
      final avgPerAnimal = totalMilk / animals.length;
      
      insights.add(ManagementInsight(
        title: 'Productividad Lechera General',
        description: 'Análisis de la producción lechera del hato',
        category: 'production',
        data: {
          'total_milk': totalMilk,
          'average_per_animal': avgPerAnimal,
          'total_animals': animals.length,
          'milk_records': milkRecords.length,
        },
        recommendations: [
          if (avgPerAnimal < 15) 'Mejorar nutrición general del hato',
          if (milkRecords.length < (animals.length * 7)) 'Aumentar frecuencia de registros',
          'Identificar animales de mayor producción para mejora genética',
        ],
      ));
    }

    // Insight de utilización de potreros
    final animalsInPastures = animals.where((a) => a.currentPastureId != null).length;
    final utilizationRate = animalsInPastures / pastures.length;

    insights.add(ManagementInsight(
      title: 'Utilización de Potreros',
      description: 'Análisis del uso de potreros disponibles',
      category: 'pasture',
      data: {
        'total_pastures': pastures.length,
        'animals_in_pastures': animalsInPastures,
        'utilization_rate': utilizationRate,
        'available_pastures': pastures.length - animalsInPastures,
      },
      recommendations: [
        if (utilizationRate > 0.8) 'Considerar ampliación de área de pastoreo',
        if (utilizationRate < 0.5) 'Optimizar uso de potreros disponibles',
        'Implementar rotación sistemática de potreros',
      ],
    ));

    return insights;
  }
}
