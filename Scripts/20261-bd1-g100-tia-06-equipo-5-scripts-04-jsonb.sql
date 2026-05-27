--
-- TIA-06
-- Script 04 - Manipulación de dato JSONB en tabla perfil
-- PostgreSQL - Red Social Pascualina
--

SET search_path TO public;

-- =========================================================
-- 1. AGREGAR NUEVO CAMPO JSONB A LA TABLA PERFIL
-- =========================================================

ALTER TABLE public.perfil
ADD COLUMN IF NOT EXISTS preferencias_aprendizaje_jsonb JSONB;

-- =========================================================
-- 2. INSERTAR / CARGAR CONTENIDO JSONB EN UN PERFIL
-- Se usará el usuario con id 2 como ejemplo
-- =========================================================

UPDATE public.perfil
SET preferencias_aprendizaje_jsonb = '{
    "modalidad_preferida": "virtual",
    "horarios_favoritos": ["noche", "fin_de_semana"],
    "temas_interes": ["sql", "big_data", "iot"],
    "nivel_autoevaluado": "intermedio"
}'::jsonb
WHERE id_usuario = 2;

-- =========================================================
-- 3. CONSULTAR EL DATO JSONB COMPLETO
-- =========================================================

SELECT
    p.id_usuario                                            AS id_usuario,
    p.preferencias_aprendizaje_jsonb                        AS preferencias_aprendizaje_jsonb
FROM public.perfil p
WHERE p.id_usuario = 2;

-- =========================================================
-- 4. CONSULTAR ATRIBUTOS ESPECÍFICOS DEL JSONB
-- =========================================================

SELECT
    p.id_usuario                                                                  AS id_usuario,
    p.preferencias_aprendizaje_jsonb ->> 'modalidad_preferida'                    AS modalidad_preferida,
    p.preferencias_aprendizaje_jsonb -> 'horarios_favoritos'                      AS horarios_favoritos,
    p.preferencias_aprendizaje_jsonb -> 'temas_interes'                           AS temas_interes,
    p.preferencias_aprendizaje_jsonb ->> 'nivel_autoevaluado'                     AS nivel_autoevaluado
FROM public.perfil p
WHERE p.id_usuario = 2;

-- =========================================================
-- 5. ACTUALIZAR PARCIALMENTE EL CONTENIDO DEL JSONB
-- Ventaja: JSONB permite operaciones más prácticas de actualización
-- =========================================================

UPDATE public.perfil
SET preferencias_aprendizaje_jsonb =
    jsonb_set(
        jsonb_set(
            preferencias_aprendizaje_jsonb,
            '{modalidad_preferida}',
            '"presencial"'::jsonb,
            true
        ),
        '{nivel_autoevaluado}',
        '"avanzado"'::jsonb,
        true
    )
WHERE id_usuario = 2;

-- Verificación posterior a la actualización
SELECT
    p.id_usuario                                            AS id_usuario,
    p.preferencias_aprendizaje_jsonb                        AS preferencias_aprendizaje_jsonb
FROM public.perfil p
WHERE p.id_usuario = 2;

-- =========================================================
-- 6. ELIMINAR UNA CLAVE ESPECÍFICA DEL JSONB
-- =========================================================

UPDATE public.perfil
SET preferencias_aprendizaje_jsonb =
    preferencias_aprendizaje_jsonb - 'horarios_favoritos'
WHERE id_usuario = 2;

-- Verificación posterior a la eliminación de la clave
SELECT
    p.id_usuario                                            AS id_usuario,
    p.preferencias_aprendizaje_jsonb                        AS preferencias_aprendizaje_jsonb
FROM public.perfil p
WHERE p.id_usuario = 2;

-- =========================================================
-- 7. ELIMINAR EL CONTENIDO COMPLETO DEL CAMPO JSONB
-- =========================================================

UPDATE public.perfil
SET preferencias_aprendizaje_jsonb = NULL
WHERE id_usuario = 2;

-- Verificación final
SELECT
    p.id_usuario                                            AS id_usuario,
    p.preferencias_aprendizaje_jsonb                        AS preferencias_aprendizaje_jsonb
FROM public.perfil p
WHERE p.id_usuario = 2;