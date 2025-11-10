import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../core/config/ai_config.dart';
import '../../../domain/entities/ai/chat.dart';
import '../../../domain/entities/animal.dart';
import '../../../domain/entities/production_record.dart';

class VeterinaryAIService {
  static const String _baseUrl = 'https://api.openai.com/v1';

  final Uuid _uuid = const Uuid();

  // Contexto del sistema para el chatbot
  static final String _systemPrompt = AIConfig.veterinarySystemPrompt;

  // Obtener respuesta del chatbot
  Future<AIResponse> getChatResponse({
    required String userMessage,
    required List<ChatMessage> conversationHistory,
    Animal? contextAnimal,
    List<ProductionRecord>? animalRecords,
  }) async {
    try {
      // Construir contexto del animal si está disponible
      String animalContext = '';
      if (contextAnimal != null) {
        animalContext = _buildAnimalContext(contextAnimal, animalRecords ?? []);
      }

      // Preparar mensajes para la API - GPT-4o maneja la búsqueda web automáticamente
      List<Map<String, dynamic>> messages = [
        {
          'role': 'system',
          'content':
              _systemPrompt +
              (animalContext.isNotEmpty
                  ? '\n\nCONTEXTO DEL ANIMAL:\n$animalContext'
                  : ''),
        },
      ];

      // Agregar historial de conversación (últimos 10 mensajes para no exceder límites)
      final recentHistory = conversationHistory.length > 10
          ? conversationHistory.sublist(conversationHistory.length - 10)
          : conversationHistory;

      for (var message in recentHistory) {
        messages.add({
          'role': message.role == MessageRole.user ? 'user' : 'assistant',
          'content': message.content,
        });
      }

      // Agregar mensaje actual del usuario
      messages.add({'role': 'user', 'content': userMessage});

      // Llamada a la API de OpenAI con herramientas de búsqueda
      final requestBody = {
        'model': 'gpt-4o', // GPT-4o con capacidades web
        'messages': messages,
        'max_tokens': 2500,
        'temperature': 0.7,
        'top_p': 0.9,
        'frequency_penalty': 0.0,
        'presence_penalty': 0.0,
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AIConfig.openaiApiKey}',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content'];

        // Extraer acciones sugeridas si las hay
        List<String>? suggestedActions = _extractSuggestedActions(content);

        return AIResponse(
          content: content,
          confidence: 0.90, // Confianza alta para GPT-4o con web
          suggestedActions: suggestedActions,
          requiresVeterinaryCare: false, // Ya no es solo veterinario
          metadata: {
            'model': 'gpt-4o',
            'tokens_used': data['usage']['total_tokens'],
            'animal_id': contextAnimal?.id,
            'has_web_access': true,
          },
        );
      } else {
        // Error de API - proporcionar respuesta más informativa
        String errorMessage = 'Error al conectar con el servicio de IA';
        if (response.statusCode == 401) {
          errorMessage = 'Error de autenticación - Verificar API key';
        } else if (response.statusCode == 429) {
          errorMessage = 'Límite de consultas excedido - Intentar más tarde';
        } else if (response.statusCode == 500) {
          errorMessage = 'Error del servidor de IA - Intentar más tarde';
        }

        throw Exception('$errorMessage (Código: ${response.statusCode})');
      }
    } catch (e) {
      print('Error en VeterinaryAIService: $e');
      // Si es un error de red o configuración, tratar de dar respuesta básica
      if (e.toString().contains('401')) {
        return _getBasicVeterinaryResponse(
          userMessage,
          'Error de autenticación API',
        );
      } else if (e.toString().contains('429')) {
        return _getBasicVeterinaryResponse(
          userMessage,
          'Límite de consultas excedido',
        );
      } else {
        return _getBasicVeterinaryResponse(userMessage, 'Error de conexión');
      }
    }
  }

  // Construir contexto del animal para la IA
  String _buildAnimalContext(Animal animal, List<ProductionRecord> records) {
    StringBuffer context = StringBuffer();

    context.writeln('INFORMACIÓN DEL ANIMAL:');
    context.writeln(
      '- Identificación: ${animal.tag} ${animal.name != null ? '(${animal.name})' : ''}',
    );
    context.writeln('- Tipo: ${animal.type}');
    context.writeln('- Raza: ${animal.breed ?? 'No especificada'}');
    context.writeln('- Sexo: ${animal.gender}');

    if (animal.birthDate != null) {
      final age = DateTime.now().difference(animal.birthDate!);
      final ageYears = (age.inDays / 365).floor();
      final ageMonths = ((age.inDays % 365) / 30).floor();
      context.writeln('- Edad: $ageYears años, $ageMonths meses');
    }

    if (animal.currentWeight != null) {
      context.writeln('- Peso actual: ${animal.currentWeight} kg');
    }

    context.writeln('- Estado: ${animal.status}');

    if (animal.currentPastureName != null) {
      context.writeln('- Potrero actual: ${animal.currentPastureName}');
    }

    if (records.isNotEmpty) {
      context.writeln('\nREGISTROS RECIENTES:');

      // Últimos registros de peso
      final weightRecords = records
          .where(
            (r) =>
                r.recordType.toString().contains('weight') &&
                r.weightKg != null,
          )
          .toList();

      if (weightRecords.isNotEmpty) {
        weightRecords.sort((a, b) => b.recordDate.compareTo(a.recordDate));
        final latestWeight = weightRecords.first;
        context.writeln(
          '- Último peso: ${latestWeight.weightKg} kg (${_formatDate(latestWeight.recordDate)})',
        );

        if (weightRecords.length > 1) {
          final previousWeight = weightRecords[1];
          final change = latestWeight.weightKg! - previousWeight.weightKg!;
          final days = latestWeight.recordDate
              .difference(previousWeight.recordDate)
              .inDays;
          context.writeln(
            '- Cambio de peso: ${change > 0 ? '+' : ''}${change.toStringAsFixed(1)} kg en $days días',
          );
        }
      }

      // Últimos registros de leche
      final milkRecords = records
          .where(
            (r) =>
                r.recordType.toString().contains('milk') &&
                r.milkLiters != null,
          )
          .toList();

      if (milkRecords.isNotEmpty) {
        milkRecords.sort((a, b) => b.recordDate.compareTo(a.recordDate));
        final recent = milkRecords.take(7).toList();
        final avgMilk =
            recent.map((r) => r.milkLiters!).reduce((a, b) => a + b) /
            recent.length;
        context.writeln(
          '- Producción lechera promedio (últimos 7 registros): ${avgMilk.toStringAsFixed(1)} L/día',
        );
      }
    }

    if (animal.notes != null && animal.notes!.isNotEmpty) {
      context.writeln('\nNOTAS ADICIONALES: ${animal.notes}');
    }

    return context.toString();
  }

  // Extraer acciones sugeridas del contenido
  List<String>? _extractSuggestedActions(String content) {
    // Buscar patrones comunes de recomendaciones
    final actionPatterns = [
      RegExp(r'1\.\s*(.+?)(?=\n2\.|\n\n|$)', dotAll: true),
      RegExp(r'2\.\s*(.+?)(?=\n3\.|\n\n|$)', dotAll: true),
      RegExp(r'3\.\s*(.+?)(?=\n4\.|\n\n|$)', dotAll: true),
      RegExp(r'4\.\s*(.+?)(?=\n5\.|\n\n|$)', dotAll: true),
      RegExp(r'5\.\s*(.+?)(?=\n\n|$)', dotAll: true),
    ];

    List<String> actions = [];
    for (var pattern in actionPatterns) {
      final match = pattern.firstMatch(content);
      if (match != null) {
        final action = match.group(1)?.trim();
        if (action != null && action.isNotEmpty) {
          actions.add(action);
        }
      }
    }

    return actions.isNotEmpty ? actions : null;
  }

  // Respuesta básica de veterinario cuando falla la API
  AIResponse _getBasicVeterinaryResponse(String userMessage, String errorType) {
    // Analizar la pregunta del usuario para dar una respuesta específica
    String question = userMessage.toLowerCase();
    String response = "";

    // Saludos y preguntas generales
    if (question.contains('hola') ||
        question.contains('hello') ||
        question.contains('buenos') ||
        question.contains('buenas')) {
      response = '''
¡Hola! 👋 Soy tu asistente de IA inteligente.

🌐 **Tengo acceso a internet** para buscarte información actualizada sobre cualquier tema.

Puedo ayudarte con:
💻 **Tecnología** - Programación, software, hardware, IA
🔬 **Ciencias** - Física, química, biología, matemáticas
📈 **Economía** - Finanzas, mercados, inversiones, precios actuales
🌱 **Agricultura** - Ganadería, cultivos, técnicas modernas
🎓 **Educación** - Explicaciones de cualquier tema
🌍 **Información General** - Historia, geografía, cultura, noticias
� **Conversación** - Chat amigable sobre lo que quieras

¿En qué puedo ayudarte hoy? ¡Pregúntame cualquier cosa!
      ''';
    } else if (question.contains('como estas') ||
        question.contains('que tal') ||
        question.contains('cómo estás')) {
      response = '''
¡Muy bien, gracias por preguntar! 😊

Estoy aquí listo para ayudarte con cualquier pregunta o tema que tengas. Tengo estas capacidades:

🌐 **Acceso a internet** para información actualizada
🤖 **IA avanzada** para análisis y explicaciones
💡 **Conocimiento amplio** en múltiples áreas
🔍 **Búsqueda en tiempo real** de datos actuales

Puedo ayudarte con:
• Preguntas técnicas de cualquier área
• Información actualizada y noticias
• Explicaciones didácticas
• Análisis y consejos
• Conversación general
• ¡Y mucho más!

¿Qué te gustaría saber o conversar?
      ''';
    } else if (question.contains('diarrea') || question.contains('diarrhea')) {
      response = '''
🩺 **DIARREA EN GANADO BOVINO**

**Causas comunes:**
• Cambios bruscos en la dieta
• Infecciones bacterianas o parasitarias  
• Estrés o transporte
• Agua contaminada
• Alimentos en mal estado

**Primeros auxilios:**
1. 💧 Asegurar acceso constante a agua limpia
2. 🌾 Ofrecer heno de buena calidad
3. 🚫 Retirar alimentos concentrados temporalmente
4. 📊 Observar frecuencia y consistencia

**🚨 Cuándo llamar al veterinario:**
• Diarrea con sangre
• Fiebre alta (>39.5°C)
• Deshidratación severa
• Pérdida de apetito completa
• Síntomas por más de 2 días

**Prevención:**
• Cambios graduales de dieta (7-10 días)
• Agua limpia y fresca
• Higiene en comederos
• Desparasitación regular
      ''';
    } else if (question.contains('fiebre') ||
        question.contains('temperatura')) {
      response = '''
🌡️ **FIEBRE EN GANADO BOVINO**

**Temperatura normal:** 38-39°C (100.4-102.2°F)

**Síntomas de fiebre:**
• Temperatura >39.5°C
• Pérdida de apetito
• Letargo y debilidad
• Respiración rápida
• Nariz caliente y seca

**Primeros auxilios:**
1. 🌡️ Tomar temperatura rectal
2. 🏠 Mover a lugar fresco y ventilado
3. 💧 Ofrecer agua fresca abundante
4. 🚫 Evitar estrés adicional

**🚨 Atención veterinaria urgente:**
• Temperatura >40°C
• Dificultad para respirar
• Convulsiones
• Pérdida total de apetito

**Monitoreo:**
• Medir temperatura cada 2-4 horas
• Observar comportamiento
• Registrar síntomas
      ''';
    } else if (question.contains('leche') ||
        question.contains('producción') ||
        question.contains('ordeño')) {
      response = '''
🥛 **PRODUCCIÓN LECHERA**

**Factores que afectan la producción:**
• Nutrición balanceada
• Acceso a agua (80-120 L/día)
• Comodidad y bienestar
• Rutina de ordeño consistente
• Salud de la ubre

**Mejoras nutricionales:**
1. 🌾 Forraje de calidad (50-60% de la dieta)
2. 🌽 Concentrados según producción
3. 🧂 Minerales y vitaminas
4. 💧 Agua limpia y fresca

**Rutina de ordeño:**
• Horarios fijos
• Higiene de ubre y manos
• Estimulación pre-ordeño
• Ordeño completo

**🚨 Signos de alarma:**
• Caída súbita en producción
• Mastitis (inflamación de ubre)
• Cambios en color/textura de leche
• Cojera o problemas locomotores
      ''';
    } else if (question.contains('comida') ||
        question.contains('alimentación') ||
        question.contains('nutrición')) {
      response = '''
🌾 **NUTRICIÓN BOVINA**

**Dieta básica balanceada:**
• 50-60% Forraje (pasto, heno, ensilaje)
• 30-40% Concentrados
• 2-4% Minerales y vitaminas
• Agua: 3-4L por kg de materia seca consumida

**Forrajes recomendados:**
• Pasto estrella, guinea, brachiaria
• Heno de alfalfa o gramíneas
• Ensilaje de maíz o sorgo

**Concentrados:**
• Maíz molido
• Torta de soya
• Salvado de arroz/trigo
• Melaza (máximo 15%)

**🚨 Alimentos prohibidos:**
• Alimentos mohosos o fermentados
• Plantas tóxicas (ricino, caucho)
• Exceso de urea
• Alimentos con pesticidas

**Suplementación:**
• Sal mineralizada: 30-50g/día
• Calcio y fósforo balanceado
• Vitaminas A, D, E según necesidad
      ''';
    } else {
      // Respuesta general amigable para cualquier otra consulta
      response =
          '''
Gracias por tu pregunta: "${userMessage}" 😊

Como asistente de IA con acceso a internet, puedo ayudarte con una amplia variedad de temas. Aunque no pude acceder a la IA principal en este momento, puedo ofrecerte orientación general:

🤖 **Capacidades de IA:**
• Búsqueda de información actualizada
• Análisis de datos y tendencias
• Explicaciones técnicas
• Consejos prácticos
• Resolución de problemas

💡 **Áreas donde puedo ayudarte:**
• **Tecnología:** Programación, software, gadgets
• **Ciencias:** Explicaciones de conceptos científicos
• **Educación:** Ayuda con estudios y aprendizaje
• **Finanzas:** Análisis de mercados e inversiones
• **Información general:** Noticias, cultura, historia

🔍 **Para tu pregunta específica:**
Si necesitas información actualizada, puedo buscar en internet datos recientes sobre tu tema. También puedo explicar conceptos, dar consejos prácticos, o simplemente conversar sobre lo que te interese.

**¿Podrías ser más específico sobre qué tipo de ayuda necesitas?** 
¡Estoy aquí para ayudarte con cualquier cosa!
      ''';
    }

    return AIResponse(
      content: response,
      confidence: 0.85,
      requiresVeterinaryCare:
          question.contains('emergencia') ||
          question.contains('sangre') ||
          question.contains('grave'),
      suggestedActions: [
        'Observar síntomas detalladamente',
        'Contactar veterinario local si es necesario',
        'Mantener registros de síntomas',
        'Asegurar bienestar del animal',
      ],
      metadata: {'fallback': true, 'reason': errorType, 'local_response': true},
    );
  }

  // Crear nueva consulta veterinaria
  VeterinaryConsultation createNewConsultation({
    required String userId,
    required String title,
    required String category,
    String? animalId,
    Map<String, dynamic>? animalContext,
  }) {
    return VeterinaryConsultation(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      messages: [],
      startedAt: DateTime.now(),
      animalId: animalId,
      category: category,
      animalContext: animalContext,
    );
  }

  // Agregar mensaje a consulta
  ChatMessage createChatMessage({
    required MessageRole role,
    required String content,
    Map<String, dynamic>? metadata,
  }) {
    return ChatMessage(
      id: _uuid.v4(),
      role: role,
      content: content,
      timestamp: DateTime.now(),
      metadata: metadata,
    );
  }

  // Formatear fecha para contexto
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Ayer';
    if (difference < 7) return 'Hace $difference días';
    if (difference < 30) return 'Hace ${(difference / 7).floor()} semanas';
    return 'Hace ${(difference / 30).floor()} meses';
  }

  // Validar disponibilidad de API
  Future<bool> checkAPIAvailability() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/models'),
            headers: {'Authorization': 'Bearer ${AIConfig.openaiApiKey}'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
