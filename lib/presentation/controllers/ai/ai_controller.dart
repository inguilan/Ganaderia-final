import 'package:get/get.dart';

import '../../../core/config/supabase_config.dart';
import '../../../data/repositories/animal_repository_impl.dart';
import '../../../data/repositories/pasture_repository_impl.dart';
import '../../../data/repositories/production_repository_impl.dart';
import '../../../data/services/ai/prediction_service.dart';
import '../../../data/services/ai/recommendation_service.dart';
import '../../../data/services/ai/veterinary_ai_service.dart';
import '../../../domain/entities/ai/chat.dart';
import '../../../domain/entities/ai/prediction.dart';
import '../../../domain/entities/ai/recommendation.dart';
import '../../../domain/entities/animal.dart';
import '../../../domain/entities/production_record.dart';

class AIController extends GetxController {
  // Servicios
  final VeterinaryAIService _veterinaryService = VeterinaryAIService();
  final AnimalRepositoryImpl _animalRepository = AnimalRepositoryImpl();
  final ProductionRepositoryImpl _productionRepository =
      ProductionRepositoryImpl();
  final PastureRepositoryImpl _pastureRepository = PastureRepositoryImpl();

  // Estados observables
  final RxBool isLoadingPredictions = false.obs;
  final RxBool isLoadingRecommendations = false.obs;
  final RxBool isLoadingChat = false.obs;
  final RxString errorMessage = ''.obs;

  // Datos de IA
  final RxList<MilkPrediction> milkPredictions = <MilkPrediction>[].obs;
  final RxList<WeightPrediction> weightPredictions = <WeightPrediction>[].obs;
  final RxList<Recommendation> recommendations = <Recommendation>[].obs;
  final RxList<ManagementInsight> managementInsights =
      <ManagementInsight>[].obs;

  // Chatbot
  final RxList<VeterinaryConsultation> consultations =
      <VeterinaryConsultation>[].obs;
  final Rx<VeterinaryConsultation?> activeConsultation =
      Rx<VeterinaryConsultation?>(null);

  // Metadatos de actualización
  final Rx<DateTime?> lastPredictionUpdate = Rx<DateTime?>(null);
  final Rx<DateTime?> lastRecommendationUpdate = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
  }

  // ===========================================
  // PREDICCIONES
  // ===========================================

  // Generar predicciones para un animal específico
  Future<void> generatePredictionsForAnimal(String animalId) async {
    try {
      isLoadingPredictions.value = true;
      errorMessage.value = '';

      final user = SupabaseConfig.currentUser;
      if (user == null) {
        errorMessage.value = 'Usuario no autenticado';
        return;
      }

      // Obtener datos del animal
      final animal = await _animalRepository.getAnimalById(animalId);

      // Obtener registros de producción
      final records = await _productionRepository.getRecordsByAnimal(animalId);

      // Generar predicción de leche
      if (animal.type.toString().contains('cattle') ||
          animal.type.toString().contains('dairy')) {
        final milkPrediction = PredictionService.predictMilkProduction(
          animal,
          records,
        );

        // Actualizar o agregar predicción
        final existingIndex = milkPredictions.indexWhere(
          (p) => p.animalId == animalId,
        );
        if (existingIndex != -1) {
          milkPredictions[existingIndex] = milkPrediction;
        } else {
          milkPredictions.add(milkPrediction);
        }
      }

      // Generar predicción de peso
      final weightPrediction = PredictionService.predictWeight(animal, records);

      final existingWeightIndex = weightPredictions.indexWhere(
        (p) => p.animalId == animalId,
      );
      if (existingWeightIndex != -1) {
        weightPredictions[existingWeightIndex] = weightPrediction;
      } else {
        weightPredictions.add(weightPrediction);
      }

      // Actualizar timestamp
      lastPredictionUpdate.value = DateTime.now();
    } catch (e) {
      errorMessage.value = 'Error generando predicciones: $e';
      print('Error en generatePredictionsForAnimal: $e');
    } finally {
      isLoadingPredictions.value = false;
    }
  }

  // Generar predicciones para todos los animales
  Future<void> generateAllPredictions() async {
    try {
      isLoadingPredictions.value = true;
      errorMessage.value = '';

      final user = SupabaseConfig.currentUser;
      if (user == null) {
        errorMessage.value = 'Usuario no autenticado';
        return;
      }

      final animals = await _animalRepository.getAllAnimals();

      // Limpiar predicciones anteriores
      milkPredictions.clear();
      weightPredictions.clear();

      for (var animal in animals) {
        await generatePredictionsForAnimal(animal.id);
      }
    } catch (e) {
      errorMessage.value = 'Error generando predicciones: $e';
      print('Error en generateAllPredictions: $e');
    }
  }

  // ===========================================
  // RECOMENDACIONES
  // ===========================================

  // Generar recomendaciones para un animal específico
  Future<void> generateRecommendationsForAnimal(String animalId) async {
    try {
      isLoadingRecommendations.value = true;
      errorMessage.value = '';

      final user = SupabaseConfig.currentUser;
      if (user == null) {
        errorMessage.value = 'Usuario no autenticado';
        return;
      }

      // Obtener datos necesarios
      final animal = await _animalRepository.getAnimalById(animalId);

      final records = await _productionRepository.getRecordsByAnimal(animalId);
      final pastures = await _pastureRepository.getAllPastures();

      // Obtener predicciones si están disponibles
      final milkPrediction = milkPredictions.firstWhereOrNull(
        (p) => p.animalId == animalId,
      );
      final weightPrediction = weightPredictions.firstWhereOrNull(
        (p) => p.animalId == animalId,
      );

      // Generar recomendaciones
      final newRecommendations = RecommendationService.generateRecommendations(
        animal: animal,
        records: records,
        pastures: pastures,
        milkPrediction: milkPrediction,
        weightPrediction: weightPrediction,
      );

      // Remover recomendaciones anteriores del mismo animal
      recommendations.removeWhere((r) => r.animalId == animalId);

      // Agregar nuevas recomendaciones
      recommendations.addAll(newRecommendations);

      // Actualizar timestamp
      lastRecommendationUpdate.value = DateTime.now();
    } catch (e) {
      errorMessage.value = 'Error generando recomendaciones: $e';
      print('Error en generateRecommendationsForAnimal: $e');
    } finally {
      isLoadingRecommendations.value = false;
    }
  }

  // Generar recomendaciones para todos los animales
  Future<void> generateAllRecommendations() async {
    try {
      isLoadingRecommendations.value = true;
      errorMessage.value = '';

      final user = SupabaseConfig.currentUser;
      if (user == null) {
        errorMessage.value = 'Usuario no autenticado';
        return;
      }

      final animals = await _animalRepository.getAllAnimals();

      // Limpiar recomendaciones anteriores
      recommendations.clear();

      for (var animal in animals) {
        await generateRecommendationsForAnimal(animal.id);
      }

      // Generar insights de manejo general
      await _generateManagementInsights();
    } catch (e) {
      errorMessage.value = 'Error generando recomendaciones: $e';
      print('Error en generateAllRecommendations: $e');
    }
  }

  // Generar insights de manejo general
  Future<void> _generateManagementInsights() async {
    try {
      final user = SupabaseConfig.currentUser;
      if (user == null) return;

      final animals = await _animalRepository.getAllAnimals();
      final allRecords = await _productionRepository.getAllRecords();
      final pastures = await _pastureRepository.getAllPastures();

      final insights = RecommendationService.generateManagementInsights(
        animals: animals,
        allRecords: allRecords,
        pastures: pastures,
      );

      managementInsights.assignAll(insights);
    } catch (e) {
      print('Error generando insights de manejo: $e');
    }
  }

  // Marcar recomendación como completada
  void markRecommendationCompleted(String recommendationId) {
    final index = recommendations.indexWhere((r) => r.id == recommendationId);
    if (index != -1) {
      final updatedRecommendation = Recommendation(
        id: recommendations[index].id,
        title: recommendations[index].title,
        description: recommendations[index].description,
        type: recommendations[index].type,
        priority: recommendations[index].priority,
        animalId: recommendations[index].animalId,
        pastureId: recommendations[index].pastureId,
        createdAt: recommendations[index].createdAt,
        dueDate: recommendations[index].dueDate,
        isCompleted: true,
        actions: recommendations[index].actions,
        metadata: recommendations[index].metadata,
      );
      recommendations[index] = updatedRecommendation;
    }
  }

  // ===========================================
  // CHATBOT VETERINARIO
  // ===========================================

  // Crear nueva consulta veterinaria
  void createNewConsultation({
    required String title,
    required String category,
    String? animalId,
  }) {
    final user = SupabaseConfig.currentUser;
    if (user == null) return;

    final consultation = _veterinaryService.createNewConsultation(
      userId: user.id,
      title: title,
      category: category,
      animalId: animalId,
    );

    consultations.add(consultation);
    activeConsultation.value = consultation;
  }

  // Enviar mensaje al chatbot
  Future<void> sendChatMessage(String message) async {
    final consultation = activeConsultation.value;
    if (consultation == null) return;

    try {
      isLoadingChat.value = true;
      errorMessage.value = '';

      // Crear mensaje del usuario
      final userMessage = _veterinaryService.createChatMessage(
        role: MessageRole.user,
        content: message,
      );

      // Agregar mensaje del usuario a la consulta
      consultation.messages.add(userMessage);

      // Obtener contexto del animal si está disponible
      Animal? contextAnimal;
      List<ProductionRecord>? animalRecords;

      if (consultation.animalId != null) {
        final user = SupabaseConfig.currentUser;
        if (user != null) {
          contextAnimal = await _animalRepository.getAnimalById(
            consultation.animalId!,
          );
          animalRecords = await _productionRepository.getRecordsByAnimal(
            consultation.animalId!,
          );
        }
      }

      // Obtener respuesta de la IA
      final aiResponse = await _veterinaryService.getChatResponse(
        userMessage: message,
        conversationHistory: consultation.messages,
        contextAnimal: contextAnimal,
        animalRecords: animalRecords,
      );

      // Crear mensaje de respuesta
      final assistantMessage = _veterinaryService.createChatMessage(
        role: MessageRole.assistant,
        content: aiResponse.content,
        metadata: {
          'confidence': aiResponse.confidence,
          'requires_veterinary_care': aiResponse.requiresVeterinaryCare,
          'suggested_actions': aiResponse.suggestedActions,
        },
      );

      // Agregar respuesta a la consulta
      consultation.messages.add(assistantMessage);

      // Actualizar la consulta activa
      activeConsultation.refresh();

      // Mostrar alerta si requiere atención veterinaria
      if (aiResponse.requiresVeterinaryCare) {
        Get.snackbar(
          '⚠️ Atención Veterinaria',
          'Se recomienda consulta veterinaria presencial',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      errorMessage.value = 'Error enviando mensaje: $e';
      print('Error en sendChatMessage: $e');

      Get.snackbar(
        'Error',
        'No se pudo enviar el mensaje. Inténtalo de nuevo.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingChat.value = false;
    }
  }

  // Cambiar consulta activa
  void setActiveConsultation(VeterinaryConsultation consultation) {
    activeConsultation.value = consultation;
  }

  // Finalizar consulta activa
  void endActiveConsultation() {
    final consultation = activeConsultation.value;
    if (consultation != null) {
      // Como endedAt es final, creamos una nueva consulta con la fecha de fin
      final updatedConsultation = VeterinaryConsultation(
        id: consultation.id,
        userId: consultation.userId,
        title: consultation.title,
        messages: consultation.messages,
        startedAt: consultation.startedAt,
        endedAt: DateTime.now(),
        animalId: consultation.animalId,
        category: consultation.category,
        animalContext: consultation.animalContext,
      );

      // Actualizar en la lista de consultas
      final index = consultations.indexWhere((c) => c.id == consultation.id);
      if (index != -1) {
        consultations[index] = updatedConsultation;
      }

      activeConsultation.value = null;
    }
  }

  Map<String, dynamic> getAIStatistics() {
    return {
      'total_predictions': milkPredictions.length + weightPredictions.length,
      'active_recommendations': recommendations
          .where((r) => !r.isCompleted)
          .length,
      'total_recommendations': recommendations.length,
      'consultations': consultations.length,
      'urgent_recommendations': recommendations
          .where((r) => r.priority == Priority.urgent)
          .length,
      'insights': managementInsights.length,
    };
  }

  // Limpiar todos los datos de IA
  void clearAllAIData() {
    milkPredictions.clear();
    weightPredictions.clear();
    recommendations.clear();
    managementInsights.clear();
    consultations.clear();
    activeConsultation.value = null;
    errorMessage.value = '';
  }

  // Actualizar todo (predicciones + recomendaciones)
  Future<void> updateAllAIData() async {
    await generateAllPredictions();
    await generateAllRecommendations();
  }
}
