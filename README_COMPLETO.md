# 🎯 Ganadería App - Guía Completa de Configuración

## 📋 Resumen del Sistema

App de gestión ganadera con:
- ✅ Autenticación multi-usuario (Supabase Auth)
- ✅ Gestión de animales (vacas, terneros, toros)
- ✅ Gestión de potreros
- ✅ Registros de producción (leche y peso)
- ✅ Dashboard con estadísticas y gráficas
- ✅ Separación total de datos por usuario (RLS)

---

## 🚀 Configuración Inicial

### 1. Base de Datos Supabase

**Archivo:** `supabase_schema.sql`

Este archivo contiene TODO lo necesario:
- Tablas (animals, pastures, production_records, animal_pasture_assignments)
- Columnas user_id para separación de datos
- Índices para rendimiento
- Políticas RLS para seguridad
- Vistas (farm_statistics, daily_milk_production, animals_with_pasture)
- Triggers para updated_at

**Ejecutar en Supabase SQL Editor:**
1. Ve a https://supabase.com/dashboard
2. Selecciona tu proyecto
3. Click en SQL Editor
4. Copia y pega TODO el contenido de `supabase_schema.sql`
5. Click en RUN

---

## 👥 Usuarios de Prueba

### Usuario 1: David
- Email: luis@gmail.com
- ID: bffc738e-3634-4455-b072-6d0ec7cc8786
- Datos: 3 animales, 4 registros de producción

### Usuario 2: Luis
- Email: dg4834307@gmail.com
- ID: c2f42cd3-70c3-4832-bf3e-0019f84f5e54
- Datos: 1 animal, 2 registros de producción

---

## 🔧 Solución de Problemas Comunes

### Problema 1: "Veo datos de otros usuarios"

**Causa:** Datos antiguos sin `user_id` asignado

**Solución:**
```sql
-- Eliminar datos sin dueño
DELETE FROM production_records WHERE user_id IS NULL;
DELETE FROM animal_pasture_assignments 
WHERE animal_id IN (SELECT id FROM animals WHERE user_id IS NULL);
DELETE FROM animals WHERE user_id IS NULL;
DELETE FROM pastures WHERE user_id IS NULL;
```

### Problema 2: "Dashboard muestra todos 0"

**Causa:** Las vistas no tienen `security_invoker = on`

**Solución:** Ya está en `supabase_schema.sql`, líneas finales:
```sql
ALTER VIEW farm_statistics SET (security_invoker = on);
ALTER VIEW daily_milk_production SET (security_invoker = on);
ALTER VIEW animals_with_pasture SET (security_invoker = on);
```

### Problema 3: "Overflow en tarjetas del dashboard"

**Solución:** Ya corregido en el código - agregados:
- `maxLines` y `overflow: TextOverflow.ellipsis`
- `FittedBox` para ajustar texto automáticamente
- `SizedBox` para espaciado

---

## ✅ Verificación del Sistema

### Verificar RLS Activo:
```sql
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename IN ('animals', 'pastures', 'production_records')
AND schemaname = 'public';
-- Debe devolver TRUE para todas
```

### Verificar Separación de Datos:
```sql
SELECT 
    'animals' as tabla,
    user_id,
    COUNT(*) as cantidad
FROM animals
GROUP BY user_id
UNION ALL
SELECT 
    'pastures' as tabla,
    user_id,
    COUNT(*) as cantidad
FROM pastures
GROUP BY user_id;
```

### Probar Vistas (desde la app, NO desde SQL Editor):
Las vistas devuelven 0 en SQL Editor porque `auth.uid()` es NULL.
Solo funcionan cuando hay un usuario autenticado en la app.

---

## 🎨 Características del Dashboard

- **Tarjetas con Gradientes**: Total Animales, Vacas, Potreros, Leche Hoy
- **Responsive**: 2 columnas móvil, 4 columnas tablet/desktop
- **Promedios**: Leche (7 días), Peso (30 días)
- **Gráficas**: Producción de leche (7 días), Peso promedio semanal
- **User ID visible**: En el subtítulo del AppBar para debugging

---

## 📱 Estructura del Proyecto

```
lib/
  ├── core/
  │   ├── config/
  │   └── constants/
  ├── data/
  │   ├── models/          # Modelos con user_id
  │   └── repositories/    # Repositories con filtros por user_id
  ├── domain/
  │   ├── entities/
  │   └── repositories/
  └── presentation/
      ├── controllers/     # GetX controllers
      ├── pages/          # Páginas (dashboard, animals, etc.)
      └── widgets/        # Widgets reutilizables
```

---

## 🔐 Seguridad (RLS)

Cada tabla tiene 4 políticas:
1. **SELECT**: Solo ve sus datos
2. **INSERT**: Solo puede insertar con su user_id
3. **UPDATE**: Solo puede actualizar sus datos
4. **DELETE**: Solo puede eliminar sus datos

Las vistas usan `auth.uid()` para filtrar automáticamente.

---

## 🚦 Comandos Útiles

```bash
# Hot Restart
Ctrl + Shift + F5

# Ver logs en tiempo real
flutter run --verbose

# Limpiar build
flutter clean && flutter pub get
```

---

## 📝 Notas Importantes

1. ✅ Siempre hacer Hot Restart después de cambios en Supabase
2. ✅ Las vistas solo funcionan desde la app (no desde SQL Editor)
3. ✅ Cada nuevo dato debe incluir user_id automáticamente
4. ✅ RLS debe estar activo en todas las tablas
5. ✅ `security_invoker = on` debe estar en todas las vistas

---

## 🎯 Checklist de Configuración

- [ ] Ejecutar `supabase_schema.sql` completo
- [ ] Verificar que RLS está activo (query arriba)
- [ ] Verificar que vistas tienen `security_invoker = on`
- [ ] Asignar `user_id` a datos antiguos (o eliminarlos)
- [ ] Hot Restart de la app
- [ ] Probar con 2 usuarios diferentes
- [ ] Verificar que no se mezclan datos

---

¡Sistema listo para producción! 🚀
