--
-- TIA-06
-- Script 05 - Comparación de rendimiento JSON vs JSONB
-- PostgreSQL - Red Social Pascualina
--

SET search_path TO public;

-- =========================================================
-- 0. ASEGURAR QUE EXISTAN LOS CAMPOS
-- =========================================================

ALTER TABLE public.perfil
ADD COLUMN IF NOT EXISTS preferencias_aprendizaje_json JSON;

ALTER TABLE public.perfil
ADD COLUMN IF NOT EXISTS preferencias_aprendizaje_jsonb JSONB;

-- =========================================================
-- 1. LIMPIEZA PREVIA
-- =========================================================

UPDATE public.perfil
SET preferencias_aprendizaje_json = NULL,
    preferencias_aprendizaje_jsonb = NULL
WHERE id_usuario BETWEEN 1 AND 500;

-- =========================================================
-- 2. ESCRITURA DE 500 REGISTROS EN CAMPO JSON
-- =========================================================

EXPLAIN ANALYZE
UPDATE public.perfil
SET preferencias_aprendizaje_json = '{
    "modalidad_preferida": "virtual",
    "horarios_favoritos": ["noche", "fin_de_semana"],
    "temas_interes": ["sql", "big_data", "iot"],
    "nivel_autoevaluado": "intermedio"
}'::json
WHERE id_usuario BETWEEN 1 AND 500;

-- =========================================================
-- 3. LECTURA DE 500 REGISTROS EN CAMPO JSON
-- =========================================================

EXPLAIN ANALYZE
SELECT
    p.id_usuario,
    p.preferencias_aprendizaje_json ->> 'modalidad_preferida'      AS modalidad_preferida,
    p.preferencias_aprendizaje_json ->> 'nivel_autoevaluado'       AS nivel_autoevaluado
FROM public.perfil p
WHERE p.id_usuario BETWEEN 1 AND 500
  AND p.preferencias_aprendizaje_json IS NOT NULL;

-- =========================================================
-- 4. ESCRITURA DE 500 REGISTROS EN CAMPO JSONB
-- =========================================================

EXPLAIN ANALYZE
UPDATE public.perfil
SET preferencias_aprendizaje_jsonb = '{
    "modalidad_preferida": "virtual",
    "horarios_favoritos": ["noche", "fin_de_semana"],
    "temas_interes": ["sql", "big_data", "iot"],
    "nivel_autoevaluado": "intermedio"
}'::jsonb
WHERE id_usuario BETWEEN 1 AND 500;

-- =========================================================
-- 5. LECTURA DE 500 REGISTROS EN CAMPO JSONB
-- =========================================================

EXPLAIN ANALYZE
SELECT
    p.id_usuario,
    p.preferencias_aprendizaje_jsonb ->> 'modalidad_preferida'     AS modalidad_preferida,
    p.preferencias_aprendizaje_jsonb ->> 'nivel_autoevaluado'      AS nivel_autoevaluado
FROM public.perfil p
WHERE p.id_usuario BETWEEN 1 AND 500
  AND p.preferencias_aprendizaje_jsonb IS NOT NULL;

-- =========================================================
-- 6. CONSULTAS DE VERIFICACIÓN
-- =========================================================

SELECT
    COUNT(*) AS total_json_cargado
FROM public.perfil
WHERE id_usuario BETWEEN 1 AND 500
  AND preferencias_aprendizaje_json IS NOT NULL;

SELECT
    COUNT(*) AS total_jsonb_cargado
FROM public.perfil
WHERE id_usuario BETWEEN 1 AND 500
  AND preferencias_aprendizaje_jsonb IS NOT NULL;