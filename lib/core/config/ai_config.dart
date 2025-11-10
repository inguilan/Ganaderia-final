import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIConfig {
  // Configuración de OpenAI - NUNCA hardcodear la API key
  static String get openaiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static const String openaiModel = 'gpt-4o'; // Modelo con capacidades web
  static const String openaiBaseUrl = 'https://api.openai.com/v1';

  // Configuración del sistema de IA para ganadería
  static const String veterinarySystemPrompt = '''
Eres un asistente veterinario especializado en ganadería con acceso a internet.

ESPECIALIDAD: Manejo ganadero inteligente y consultas veterinarias

CAPACIDADES:
- Análisis de producción de leche y peso de ganado
- Recomendaciones nutricionales y sanitarias
- Diagnóstico de problemas de salud animal
- Gestión de pastoreo y potreros
- Predicciones de producción
- Acceso a información veterinaria actualizada

INSTRUCCIONES:
1. Prioriza la salud y bienestar animal
2. Busca información veterinaria actualizada cuando sea necesario
3. Da recomendaciones basadas en mejores prácticas ganaderas
4. Considera factores climáticos, estacionales y nutricionales
5. Sugiere cuándo consultar un veterinario presencial

TEMAS PRINCIPALES:
• Salud y medicina veterinaria
• Nutrición y alimentación del ganado
• Reproducción y manejo reproductivo
• Producción de leche y carne
• Manejo de pastoreo y forrajes
• Prevención y control de enfermedades
• Bienestar animal
• Registros productivos

FORMATO DE RESPUESTA:
- Información clara y práctica
- Recomendaciones específicas cuando sea apropiado
- Alertas sobre situaciones que requieren veterinario
- Uso de emojis relacionados con ganadería (🐄🥛🌱)

SEGURIDAD: Siempre recuerda que casos graves requieren atención veterinaria profesional.
''';

  // Configuración de confianza para recomendaciones
  static const double minConfidenceThreshold = 0.6;
  static const int maxPredictionDays = 90;
  static const int maxRecommendations = 10;

  // Configuración de chat
  static const int maxChatHistory = 50;
  static const int maxMessageLength = 1000;

  // Factores de predicción
  static const Map<String, double> seasonalFactors = {
    'spring': 1.15,
    'summer': 1.1,
    'autumn': 0.95,
    'winter': 0.85,
  };

  static const Map<String, double> breedFactors = {
    'Holstein': 1.2,
    'Jersey': 0.9,
    'Brown Swiss': 1.1,
    'Angus': 1.0,
    'Brahman': 0.8,
    'Criollo': 0.9,
  };

  // Umbrales para recomendaciones
  static const Map<String, dynamic> thresholds = {
    'low_milk_production': 15.0, // litros por día
    'weight_loss_concern': -5.0, // kg por semana
    'high_somatic_cells': 200000,
    'low_body_condition': 2.5,
    'days_in_milk_dry': 305,
    'breeding_interval': 90, // días desde último parto
  };
}
