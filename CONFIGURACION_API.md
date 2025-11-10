# 🔑 Configuración de API Keys

## OpenAI API Key

Para usar la funcionalidad de chat con IA, necesitas configurar tu API Key de OpenAI:

### Opción 1: Variables de Entorno (Recomendado)
```bash
export OPENAI_API_KEY=tu-api-key-aqui
```

### Opción 2: Configuración Directa (Solo para desarrollo local)
1. Abre el archivo `lib/core/config/ai_config.dart`
2. Reemplaza el valor vacío de `openaiApiKey` con tu API key:
```dart
static const String openaiApiKey = 'tu-api-key-aqui';
```

**⚠️ IMPORTANTE:** Nunca subas tu API key real a repositorios públicos. Siempre mantén las credenciales seguras.

## Obtener API Key de OpenAI

1. Ve a [OpenAI Platform](https://platform.openai.com/)
2. Inicia sesión en tu cuenta
3. Ve a API Keys en tu dashboard
4. Crea una nueva API key
5. Copia la key y configúrala según las opciones anteriores

## Funcionalidades

Este chatbot utiliza **GPT-4o con acceso a internet** y puede responder:
- Preguntas generales sobre cualquier tema
- Información actualizada y noticias
- Consultas técnicas y de programación
- Precios y datos en tiempo real
- Análisis y recomendaciones

## Seguridad

- Las API keys están excluidas del control de versiones
- Usa variables de entorno en producción
- Revisa los archivos antes de hacer commit
- No compartas credenciales en código público