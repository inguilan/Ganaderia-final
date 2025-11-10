import 'lib/data/services/ai/veterinary_ai_service.dart';

void main() async {
  final service = VeterinaryAIService();

  print('🧪 Probando Chatbot de IA General con búsqueda en internet...\n');

  // Probar pregunta de tecnología
  print('1️⃣ Pregunta: "qué es la inteligencia artificial"');
  try {
    final response = await service.getChatResponse(
      userMessage: 'qué es la inteligencia artificial',
      conversationHistory: [],
    );

    print('✅ Respuesta recibida:');
    print('📝 Contenido: ${response.content.substring(0, 300)}...');
    print('🎯 Confianza: ${response.confidence}');
    print('');
  } catch (e) {
    print('❌ Error en pregunta 1: $e\n');
  }

  // Probar pregunta de información actualizada
  print('2️⃣ Pregunta: "cuál es el precio del bitcoin hoy"');
  try {
    final response = await service.getChatResponse(
      userMessage: 'cuál es el precio del bitcoin hoy',
      conversationHistory: [],
    );

    print('✅ Respuesta recibida:');
    print('📝 Contenido: ${response.content.substring(0, 300)}...');
    print('🎯 Confianza: ${response.confidence}');
    print('');
  } catch (e) {
    print('❌ Error en pregunta 2: $e\n');
  }

  // Probar saludo
  print('3️⃣ Pregunta: "hola como estas"');
  try {
    final response = await service.getChatResponse(
      userMessage: 'hola como estas',
      conversationHistory: [],
    );

    print('✅ Respuesta recibida:');
    print('📝 Contenido: ${response.content.substring(0, 300)}...');
    print('');
  } catch (e) {
    print('❌ Error en pregunta 3: $e\n');
  }

  // Probar pregunta de matemáticas
  print('4️⃣ Pregunta: "explícame qué es el teorema de pitágoras"');
  try {
    final response = await service.getChatResponse(
      userMessage: 'explícame qué es el teorema de pitágoras',
      conversationHistory: [],
    );

    print('✅ Respuesta recibida:');
    print('📝 Contenido: ${response.content.substring(0, 300)}...');
    print('');
  } catch (e) {
    print('❌ Error en pregunta 4: $e\n');
  }

  print('🏁 Pruebas completadas.');
}
