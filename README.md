# Sistema de Ganadería - Flutter

Un sistema completo de gestión ganadera desarrollado con Flutter y Supabase que permite llevar el control de animales, producción de leche, peso y manejo de potreros.

## 🐄 Características Principales

- **Gestión de Animales**: Registro completo de vacas, terneros y toros con información detallada
- **Control de Producción**: Seguimiento de producción de leche y peso de los animales
- **Manejo de Potreros**: Gestión de potreros y asignación de animales
- **Dashboard Interactivo**: Resumen visual con estadísticas y métricas importantes
- **Diseño Atractivo**: Interfaz moderna con animaciones y colores temáticos

## 📋 Prerrequisitos

### Software Necesario
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión 3.9.0 o superior)
- [Dart SDK](https://dart.dev/get-dart) (incluido con Flutter)
- [Android Studio](https://developer.android.com/studio) o [VS Code](https://code.visualstudio.com/)
- [Git](https://git-scm.com/)

### Cuenta en Supabase
- Crear una cuenta gratuita en [Supabase](https://supabase.com/)
- Crear un nuevo proyecto

## 🚀 Instalación y Configuración

### 1. Clonar el Repositorio
```bash
git clone <url-del-repositorio>
cd todo_flutter
```

### 2. Instalar Dependencias
```bash
flutter pub get
```

### 3. Configurar Supabase

#### 3.1 Configurar la Base de Datos
1. Ve a tu proyecto en Supabase
2. Dirígete a **SQL Editor**
3. Ejecuta el script completo que se encuentra en `supabase_schema.sql`

#### 3.2 Configurar Variables de Entorno
1. Copia las credenciales de tu proyecto Supabase:
   - **Project URL**: En Settings > API > Project URL
   - **Anon Key**: En Settings > API > Project API keys > anon/public

2. El archivo `.env` ya está configurado con las variables correctas:
```env
SUPABASE_URL=tu_project_url_aqui
SUPABASE_ANON_KEY=tu_anon_key_aqui
```

**⚠️ IMPORTANTE**: Reemplaza los valores con tus credenciales reales de Supabase.

## 🏃‍♂️ Ejecutar el Proyecto

### Modo Debug (Desarrollo)
```bash
# Para Chrome (Web)
flutter run -d chrome

# Para Android
flutter run -d android

# Para iOS (solo en Mac)
flutter run -d ios
```

### Modo Release (Producción)
```bash
# Para Web
flutter build web
flutter run -d chrome --release

# Para Android
flutter build apk --release
flutter install --release

# Para iOS
flutter build ios --release
```

## � Estructura del Proyecto

```
lib/
├── core/
│   ├── config/
│   │   └── supabase_config.dart      # Configuración de Supabase
│   └── constants/
│       └── app_colors.dart           # Colores del tema
├── data/
│   ├── models/                       # Modelos de datos para Supabase
│   └── repositories/                 # Implementaciones de repositorios
├── domain/
│   ├── entities/                     # Entidades del dominio
│   └── repositories/                 # Interfaces de repositorios
├── presentation/
│   ├── controllers/                  # Controladores GetX
│   ├── pages/                        # Páginas de la aplicación
│   └── widgets/                      # Widgets reutilizables
└── main.dart                         # Punto de entrada
```

## 🗄️ Base de Datos

### Tablas Principales

1. **animals**: Información de vacas, terneros y toros
2. **pastures**: Registro de potreros de la finca
3. **production_records**: Registros de peso y producción de leche
4. **animal_pasture_assignments**: Asignaciones de animales a potreros

### Vistas Útiles
- **animals_with_pasture**: Animales con información de su potrero actual
- **daily_milk_production**: Producción diaria de leche agregada
- **farm_statistics**: Estadísticas generales de la finca

## 🎨 Funcionalidades Implementadas

### Dashboard Principal ✅
- Vista general con estadísticas clave
- Navegación rápida entre secciones
- Actividad reciente
- Gráficos de producción (estructura preparada)

### Gestión de Animales ✅
- Lista de todos los animales
- Filtros por tipo y estado
- Información detallada de cada animal
- Estados: activo, vendido, enfermo, muerto

### Registro de Producción ✅
- Registro de peso de animales
- Registro de producción de leche
- Sesiones de ordeño (mañana, tarde, noche)
- Estadísticas de producción

### Manejo de Potreros ✅
- Lista de potreros disponibles
- Asignación de animales a potreros
- Control de capacidad y ocupación
- Historial de movimientos

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil y web
- **GetX**: Gestión de estado, rutas y dependencias
- **Supabase**: Backend como servicio (Base de datos PostgreSQL)
- **Animate Do**: Animaciones predefinidas
- **FL Chart**: Gráficos y visualizaciones
- **Feather Icons**: Iconografía moderna

## 🎯 Próximas Funcionalidades

Las siguientes funcionalidades están preparadas arquitecturalmente pero requieren implementación de UI:

- [ ] Formularios de creación/edición de animales
- [ ] Formularios de registro de producción
- [ ] Formularios de creación/edición de potreros
- [ ] Gráficos interactivos con FL Chart
- [ ] Sistema de notificaciones
- [ ] Reportes en PDF
- [ ] Modo offline con sincronización

## 🔧 Solución de Problemas

### Error de Inicialización de Supabase
Si ves una pantalla roja con error de inicialización:
1. Verifica que las variables en `.env` tengan los nombres correctos (`SUPABASE_URL`, `SUPABASE_ANON_KEY`)
2. Confirma que los valores sean los correctos de tu proyecto Supabase
3. Ejecuta `flutter clean` y luego `flutter pub get`

### Problemas de Dependencias
```bash
flutter clean
flutter pub get
flutter pub deps
```

### Problemas con la Web
```bash
flutter config --enable-web
flutter create --platforms web .
```

## 📞 Soporte

Para problemas o preguntas sobre el proyecto:
1. Revisa la documentación de [Flutter](https://flutter.dev/docs)
2. Consulta la documentación de [Supabase](https://supabase.com/docs)
3. Verifica que todos los pasos de configuración estén correctos

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo `LICENSE` para más detalles.

---

**Desarrollado con ❤️ para la gestión ganadera moderna**
```

### Problemas con la Web
```bash
flutter config --enable-web
flutter create --platforms web .
```

## 📞 Soporte

Para problemas o preguntas sobre el proyecto:
1. Revisa la documentación de [Flutter](https://flutter.dev/docs)
2. Consulta la documentación de [Supabase](https://supabase.com/docs)
3. Verifica que todos los pasos de configuración estén correctos

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo `LICENSE` para más detalles.

---

**Desarrollado con ❤️ para la gestión ganadera moderna**
- Lista de todos los animales
- Filtros por tipo y estado
- Información detallada de cada animal
- Estados: activo, vendido, enfermo, muerto

### Registro de Producción ✅
- Registro de peso de animales
- Registro de producción de leche
- Sesiones de ordeño (mañana, tarde, noche)
- Estadísticas de producción

### Manejo de Potreros ✅
- Lista de potreros disponibles
- Asignación de animales a potreros
- Control de capacidad y ocupación
- Historial de movimientos

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil y web
- **GetX**: Gestión de estado, rutas y dependencias
- **Supabase**: Backend como servicio (Base de datos PostgreSQL)
- **Animate Do**: Animaciones predefinidas
- **FL Chart**: Gráficos y visualizaciones
- **Feather Icons**: Iconografía moderna

## 🎯 Próximas Funcionalidades

Las siguientes funcionalidades están preparadas arquitecturalmente pero requieren implementación de UI:

- [ ] Formularios de creación/edición de animales
- [ ] Formularios de registro de producción
- [ ] Formularios de creación/edición de potreros
- [ ] Gráficos interactivos con FL Chart
- [ ] Sistema de notificaciones
- [ ] Reportes en PDF
- [ ] Modo offline con sincronización

## Configuración de la Base de Datos para Ganadería

### Configuración de Almacenamiento para Imágenes de Animales

```sql
-- Permitir subidas para usuarios autenticados:
CREATE POLICY "Authenticated uploads to livestock-images" ON storage.objects FOR INSERT TO authenticated WITH CHECK ( bucket_id = 'livestock-images' AND owner = auth.uid() );

-- Permitir lectura pública
CREATE POLICY "Public read for livestock-images" ON storage.objects FOR SELECT USING ( bucket_id = 'livestock-images' );
```

## Configuración del Proyecto

### 1. Configurar Variables de Entorno

Crea un archivo `.env` en la raíz del proyecto con tus credenciales de Supabase:

```env
SUPABASE_URL=tu_supabase_url_aqui
SUPABASE_ANON_KEY=tu_supabase_anon_key_aqui
```

### 2. Instalar Dependencias

```bash
flutter pub get
```

### 3. Ejecutar la Aplicación

```bash
flutter run
```

## Arquitectura del Proyecto

El proyecto sigue una arquitectura limpia con separación de responsabilidades:

```
lib/
├── core/
│   ├── config/          # Configuración de Supabase
│   ├── constants/       # Constantes de la aplicación
│   └── utils/          # Utilidades generales
├── data/
│   ├── models/         # Modelos de datos
│   └── repositories/   # Implementación de repositorios
├── domain/
│   ├── entities/       # Entidades del dominio
│   ├── repositories/   # Interfaces de repositorios
│   └── usecases/      # Casos de uso
└── presentation/
    ├── controllers/    # Controladores GetX
    ├── pages/         # Páginas de la aplicación
    └── widgets/       # Widgets reutilizables
```

## Funcionalidades Principales

### Gestión de Tareas

- **Crear**: Agregar nuevas tareas con título, descripción y horarios
- **Leer**: Visualizar tareas organizadas por fecha
- **Actualizar**: Modificar tareas existentes y marcar como completadas
- **Eliminar**: Remover tareas no deseadas

### Navegación por Fechas

- Selector de fechas intuitivo
- Carga automática de tareas por fecha seleccionada
- Indicadores visuales de días con tareas

### Sincronización

- Botón de recarga manual para sincronizar datos
- Indicadores de carga durante las operaciones
- Manejo de errores y estados de carga

## Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.
