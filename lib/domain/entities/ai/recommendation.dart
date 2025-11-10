enum RecommendationType {
  pasture, // Recomendación de potrero
  health, // Recomendación de salud
  nutrition, // Recomendación nutricional
  breeding, // Recomendación de reproducción
  general // Recomendación general
}

enum Priority {
  low,
  medium,
  high,
  urgent
}

class Recommendation {
  final String id;
  final String title;
  final String description;
  final RecommendationType type;
  final Priority priority;
  final String? animalId;
  final String? pastureId;
  final DateTime createdAt;
  final DateTime? dueDate;
  final bool isCompleted;
  final List<String> actions; // Acciones específicas a tomar
  final Map<String, dynamic>? metadata;

  Recommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    this.animalId,
    this.pastureId,
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
    required this.actions,
    this.metadata,
  });
}

class ManagementInsight {
  final String title;
  final String description;
  final String category; // 'production', 'health', 'pasture', 'economic'
  final Map<String, dynamic> data;
  final List<String> recommendations;
  
  ManagementInsight({
    required this.title,
    required this.description,
    required this.category,
    required this.data,
    required this.recommendations,
  });
}
