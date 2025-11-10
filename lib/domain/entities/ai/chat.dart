enum MessageRole {
  user,
  assistant,
  system
}

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata; // Para contexto adicional

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.metadata,
  });
}

class VeterinaryConsultation {
  final String id;
  final String userId;
  final String title;
  final List<ChatMessage> messages;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? animalId; // Si la consulta es sobre un animal específico
  final String category; // 'health', 'nutrition', 'reproduction', 'general'
  final Map<String, dynamic>? animalContext; // Datos del animal para contexto

  VeterinaryConsultation({
    required this.id,
    required this.userId,
    required this.title,
    required this.messages,
    required this.startedAt,
    this.endedAt,
    this.animalId,
    required this.category,
    this.animalContext,
  });
}

class AIResponse {
  final String content;
  final double confidence;
  final List<String>? suggestedActions;
  final bool requiresVeterinaryCare;
  final Map<String, dynamic>? metadata;

  AIResponse({
    required this.content,
    required this.confidence,
    this.suggestedActions,
    this.requiresVeterinaryCare = false,
    this.metadata,
  });
}
