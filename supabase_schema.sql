-- Sistema de Ganadería - Esquema de Base de Datos para Supabase
-- Este archivo contiene todas las tablas necesarias para el sistema

-- 1. Tabla de Animales (Vacas y Terneros)
CREATE TABLE IF NOT EXISTS animals (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    tag VARCHAR(20) UNIQUE NOT NULL, -- Número de identificación del animal
    name VARCHAR(100),
    type VARCHAR(20) NOT NULL CHECK (type IN ('vaca', 'ternero', 'ternera', 'toro')),
    breed VARCHAR(50), -- Raza del animal
    birth_date DATE,
    gender VARCHAR(10) CHECK (gender IN ('macho', 'hembra')),
    mother_id UUID REFERENCES animals(id), -- ID de la madre (si es ternero)
    father_id UUID REFERENCES animals(id), -- ID del padre (si es ternero)
    current_weight DECIMAL(8,2), -- Peso actual en kg
    status VARCHAR(20) DEFAULT 'activo' CHECK (status IN ('activo', 'vendido', 'muerto', 'enfermo')),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Tabla de Potreros
CREATE TABLE IF NOT EXISTS pastures (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    area_hectares DECIMAL(10,2), -- Área en hectáreas
    grass_type VARCHAR(50), -- Tipo de pasto
    capacity INTEGER, -- Capacidad máxima de animales
    status VARCHAR(20) DEFAULT 'disponible' CHECK (status IN ('disponible', 'ocupado', 'descanso', 'mantenimiento')),
    location VARCHAR(200), -- Descripción de la ubicación
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Tabla de Asignaciones Animal-Potrero
CREATE TABLE IF NOT EXISTS animal_pasture_assignments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    animal_id UUID NOT NULL REFERENCES animals(id) ON DELETE CASCADE,
    pasture_id UUID NOT NULL REFERENCES pastures(id) ON DELETE CASCADE,
    assigned_date DATE NOT NULL DEFAULT CURRENT_DATE,
    removed_date DATE,
    is_current BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Constraint para asegurar que un animal solo esté en un potrero a la vez
    CONSTRAINT unique_current_assignment 
    EXCLUDE (animal_id WITH =) WHERE (is_current = TRUE)
);

-- 4. Tabla de Registros de Producción
CREATE TABLE IF NOT EXISTS production_records (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    animal_id UUID NOT NULL REFERENCES animals(id) ON DELETE CASCADE,
    record_date DATE NOT NULL DEFAULT CURRENT_DATE,
    record_type VARCHAR(20) NOT NULL CHECK (record_type IN ('peso', 'leche')),
    
    -- Campos para registro de peso
    weight_kg DECIMAL(8,2), -- Peso en kilogramos
    
    -- Campos para registro de leche
    milk_liters DECIMAL(8,2), -- Litros de leche
    milk_session VARCHAR(10) CHECK (milk_session IN ('mañana', 'tarde', 'noche')), -- Sesión de ordeño
    
    -- Campos adicionales
    notes TEXT,
    recorded_by VARCHAR(100), -- Quien registró el dato
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Constraint para asegurar que se proporcione el campo correcto según el tipo
    CONSTRAINT valid_production_data CHECK (
        (record_type = 'peso' AND weight_kg IS NOT NULL) OR 
        (record_type = 'leche' AND milk_liters IS NOT NULL)
    )
);

-- 5. Índices para mejorar el rendimiento
CREATE INDEX IF NOT EXISTS idx_animals_type ON animals(type);
CREATE INDEX IF NOT EXISTS idx_animals_status ON animals(status);
CREATE INDEX IF NOT EXISTS idx_production_records_animal_date ON production_records(animal_id, record_date);
CREATE INDEX IF NOT EXISTS idx_production_records_type ON production_records(record_type);
CREATE INDEX IF NOT EXISTS idx_animal_pasture_current ON animal_pasture_assignments(animal_id) WHERE is_current = TRUE;

-- 6. Triggers para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_animals_updated_at ON animals;
CREATE TRIGGER update_animals_updated_at BEFORE UPDATE ON animals
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_pastures_updated_at ON pastures;
CREATE TRIGGER update_pastures_updated_at BEFORE UPDATE ON pastures
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 7. Agregar columna user_id a las tablas principales para separar datos por usuario
ALTER TABLE animals ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE pastures ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE production_records ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

-- Crear índices para mejorar rendimiento de consultas por user_id
CREATE INDEX IF NOT EXISTS idx_animals_user_id ON animals(user_id);
CREATE INDEX IF NOT EXISTS idx_pastures_user_id ON pastures(user_id);
CREATE INDEX IF NOT EXISTS idx_production_records_user_id ON production_records(user_id);

-- Políticas de seguridad RLS (Row Level Security) - Cada usuario ve solo SUS datos
ALTER TABLE animals ENABLE ROW LEVEL SECURITY;
ALTER TABLE pastures ENABLE ROW LEVEL SECURITY;
ALTER TABLE animal_pasture_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE production_records ENABLE ROW LEVEL SECURITY;

-- IMPORTANTE: Eliminar políticas antiguas que permitían acceso total
DROP POLICY IF EXISTS "Enable all operations for authenticated users" ON animals;
DROP POLICY IF EXISTS "Enable all operations for authenticated users" ON pastures;
DROP POLICY IF EXISTS "Enable all operations for authenticated users" ON animal_pasture_assignments;
DROP POLICY IF EXISTS "Enable all operations for authenticated users" ON production_records;
DROP POLICY IF EXISTS "Allow all operations on animals" ON animals;
DROP POLICY IF EXISTS "Allow all operations on pastures" ON pastures;
DROP POLICY IF EXISTS "Allow all operations on animal_pasture_assignments" ON animal_pasture_assignments;
DROP POLICY IF EXISTS "Allow all operations on production_records" ON production_records;

-- Políticas RLS para ANIMALS (cada usuario solo ve sus animales)
CREATE POLICY "Users can view their own animals"
    ON animals FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own animals"
    ON animals FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own animals"
    ON animals FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own animals"
    ON animals FOR DELETE
    USING (auth.uid() = user_id);

-- Políticas RLS para PASTURES (cada usuario solo ve sus potreros)
CREATE POLICY "Users can view their own pastures"
    ON pastures FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own pastures"
    ON pastures FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own pastures"
    ON pastures FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own pastures"
    ON pastures FOR DELETE
    USING (auth.uid() = user_id);

-- Políticas RLS para PRODUCTION_RECORDS (cada usuario solo ve sus registros)
CREATE POLICY "Users can view their own production records"
    ON production_records FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own production records"
    ON production_records FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own production records"
    ON production_records FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own production records"
    ON production_records FOR DELETE
    USING (auth.uid() = user_id);

-- Políticas RLS para ANIMAL_PASTURE_ASSIGNMENTS
CREATE POLICY "Users can view their own assignments"
    ON animal_pasture_assignments FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM animals 
            WHERE animals.id = animal_pasture_assignments.animal_id 
            AND animals.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert their own assignments"
    ON animal_pasture_assignments FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM animals 
            WHERE animals.id = animal_pasture_assignments.animal_id 
            AND animals.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can update their own assignments"
    ON animal_pasture_assignments FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM animals 
            WHERE animals.id = animal_pasture_assignments.animal_id 
            AND animals.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete their own assignments"
    ON animal_pasture_assignments FOR DELETE
    USING (
        EXISTS (
            SELECT 1 FROM animals 
            WHERE animals.id = animal_pasture_assignments.animal_id 
            AND animals.user_id = auth.uid()
        )
    );

-- Triggers para asignar user_id automáticamente al crear registros
CREATE OR REPLACE FUNCTION set_user_id_animals()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.user_id IS NULL THEN
        NEW.user_id := auth.uid();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY INVOKER;

DROP TRIGGER IF EXISTS animals_set_user_id ON animals;
CREATE TRIGGER animals_set_user_id
    BEFORE INSERT ON animals
    FOR EACH ROW
    EXECUTE FUNCTION set_user_id_animals();

CREATE OR REPLACE FUNCTION set_user_id_pastures()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.user_id IS NULL THEN
        NEW.user_id := auth.uid();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY INVOKER;

DROP TRIGGER IF EXISTS pastures_set_user_id ON pastures;
CREATE TRIGGER pastures_set_user_id
    BEFORE INSERT ON pastures
    FOR EACH ROW
    EXECUTE FUNCTION set_user_id_pastures();

CREATE OR REPLACE FUNCTION set_user_id_production_records()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.user_id IS NULL THEN
        NEW.user_id := auth.uid();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY INVOKER;

DROP TRIGGER IF EXISTS production_records_set_user_id ON production_records;
CREATE TRIGGER production_records_set_user_id
    BEFORE INSERT ON production_records
    FOR EACH ROW
    EXECUTE FUNCTION set_user_id_production_records();

-- 8. Vistas útiles para consultas comunes (filtradas por usuario)

-- Vista de animales con información de potrero actual
DROP VIEW IF EXISTS animals_with_pasture;
CREATE OR REPLACE VIEW animals_with_pasture AS
SELECT 
    a.*,
    p.name as current_pasture_name,
    p.id as current_pasture_id,
    apa.assigned_date as pasture_assigned_date
FROM animals a
LEFT JOIN animal_pasture_assignments apa ON a.id = apa.animal_id AND apa.is_current = TRUE
LEFT JOIN pastures p ON apa.pasture_id = p.id
WHERE a.user_id = auth.uid();

-- Vista de producción de leche diaria (filtrada por usuario)
DROP VIEW IF EXISTS daily_milk_production;
CREATE OR REPLACE VIEW daily_milk_production AS
SELECT 
    record_date,
    SUM(milk_liters) as total_liters,
    COUNT(*) as number_of_records,
    AVG(milk_liters) as average_liters
FROM production_records 
WHERE record_type = 'leche'
  AND user_id = auth.uid()
GROUP BY record_date
ORDER BY record_date DESC
LIMIT 30;

-- Vista de estadísticas generales de la finca (filtrada por usuario)
DROP VIEW IF EXISTS farm_statistics;
CREATE OR REPLACE VIEW farm_statistics AS
SELECT 
    (SELECT COUNT(*) FROM animals WHERE user_id = auth.uid()) as total_animals,
    (SELECT COUNT(*) FROM animals WHERE type = 'vaca' AND user_id = auth.uid()) as total_cows,
    (SELECT COUNT(*) FROM animals WHERE type IN ('ternero', 'ternera') AND user_id = auth.uid()) as total_calves,
    (SELECT COUNT(*) FROM pastures WHERE user_id = auth.uid()) as total_pastures,
    (SELECT COUNT(*) FROM pastures WHERE status = 'disponible' AND user_id = auth.uid()) as available_pastures,
    (SELECT COALESCE(SUM(milk_liters), 0) FROM production_records 
     WHERE record_type = 'leche' 
     AND record_date = CURRENT_DATE 
     AND user_id = auth.uid()) as today_milk_production,
    (SELECT COALESCE(AVG(milk_liters), 0) FROM production_records 
     WHERE record_type = 'leche' 
     AND record_date >= CURRENT_DATE - INTERVAL '7 days' 
     AND user_id = auth.uid()) as avg_milk_last_7_days,
    (SELECT COALESCE(AVG(weight_kg), 0) FROM production_records 
     WHERE record_type = 'peso' 
     AND record_date >= CURRENT_DATE - INTERVAL '30 days' 
     AND user_id = auth.uid()) as avg_weight_last_30_days;

-- IMPORTANTE: Activar security_invoker para que las vistas respeten RLS
ALTER VIEW farm_statistics SET (security_invoker = on);
ALTER VIEW daily_milk_production SET (security_invoker = on);
ALTER VIEW animals_with_pasture SET (security_invoker = on);

