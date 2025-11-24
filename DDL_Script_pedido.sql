
-- BLOQUE DE AUTOMATIZACIÓN DE DATOS
DO $$
DECLARE
    -- Definimos variables para controlar el bucle de fechas
    v_fecha_inicio DATE := CURRENT_DATE - INTERVAL '2 months';
    v_fecha_actual DATE;
    
    -- Variables para manejar los datos de la moneda en el bucle
    r_moneda RECORD;
    v_id_moneda INT;
    v_tasa_base FLOAT;
    v_tasa_simulada FLOAT;
    
BEGIN
    ---------------------------------------------------------------------------
    -- 1. DEFINICIÓN DE LAS 4 MONEDAS A PROCESAR
    -- Usamos una consulta VALUES para iterar sobre las monedas requeridas.
    ---------------------------------------------------------------------------
    FOR r_moneda IN SELECT * FROM (VALUES 
        ('Dólar Estadounidense', 'USD', '$', 4000.00), -- Nombre, Sigla, Símbolo, Tasa Base aprox
        ('Euro', 'EUR', '€', 4350.00),
        ('Libra Esterlina', 'GBP', '£', 5000.00),
        ('Yen Japonés', 'JPY', '¥', 26.00)
    ) AS t(nombre, sigla, simbolo, tasa_base)
    LOOP
    
        -----------------------------------------------------------------------
        -- REQUERIMIENTO: Validar si la moneda no existe para agregarla
        -----------------------------------------------------------------------
        -- Intentamos buscar el ID de la moneda por su Sigla
        SELECT Id INTO v_id_moneda FROM Moneda WHERE Sigla = r_moneda.sigla;

        -- Si v_id_moneda es NULL, significa que no existe, entonces insertamos
        IF v_id_moneda IS NULL THEN
            INSERT INTO Moneda (Moneda, Sigla, Simbolo, Emisor)
            VALUES (r_moneda.nombre, r_moneda.sigla, r_moneda.simbolo, 'Banco Central ' || r_moneda.sigla)
            RETURNING Id INTO v_id_moneda;
            
            RAISE NOTICE 'Moneda creada: %', r_moneda.nombre;
        ELSE
            RAISE NOTICE 'Moneda ya existente: % (ID: %)', r_moneda.nombre, v_id_moneda;
        END IF;

        -----------------------------------------------------------------------
        -- REQUERIMIENTO: Alimentar cambios diarios de los 2 últimos meses
        -----------------------------------------------------------------------
        v_fecha_actual := v_fecha_inicio;
        
        WHILE v_fecha_actual <= CURRENT_DATE LOOP
            
            -- Simulamos una fluctuación aleatoria del 5% sobre la tasa base para que los datos varíen
            -- (random() * 0.1 - 0.05) genera un factor entre -0.05 y +0.05
            v_tasa_simulada := r_moneda.tasa_base + (r_moneda.tasa_base * (random() * 0.1 - 0.05));

            -------------------------------------------------------------------
            -- REQUERIMIENTO: Validar si el cambio existe, si sí, actualizar (UPSERT)
            -------------------------------------------------------------------
            INSERT INTO CambioMoneda (IdMoneda, Fecha, Cambio)
            VALUES (v_id_moneda, v_fecha_actual, v_tasa_simulada)
            ON CONFLICT (IdMoneda, Fecha) 
            DO UPDATE SET 
                Cambio = EXCLUDED.Cambio; -- Actualiza el valor con el nuevo si ya existe la fecha
            
            -- Avanzamos al siguiente día
            v_fecha_actual := v_fecha_actual + INTERVAL '1 day';
            
        END LOOP;

    END LOOP;
    
    RAISE NOTICE 'Proceso de carga y validación finalizado correctamente.';
END $$;

