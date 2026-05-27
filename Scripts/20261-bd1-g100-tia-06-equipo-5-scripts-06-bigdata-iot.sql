--
-- TIA-06
-- Script 06 - Simulación de operaciones masivas de datos (Big Data / IoT)
-- PostgreSQL - Red Social Pascualina
--

SET search_path TO public;

-- =========================================================
-- 1. ELIMINAR TABLA SI YA EXISTE
-- =========================================================

DROP TABLE IF EXISTS public.usuario_test;

-- =========================================================
-- 2. CREAR NUEVA TABLA usuario_test
-- NO usar la tabla actual usuario
-- =========================================================

CREATE TABLE public.usuario_test (
    id_usuario_test          BIGINT GENERATED ALWAYS AS IDENTITY,
    codigo_usuario_test      VARCHAR(30) NOT NULL,
    nombres                  VARCHAR(80) NOT NULL,
    apellidos                VARCHAR(80) NOT NULL,
    correo                   VARCHAR(120) NOT NULL,
    ciudad                   VARCHAR(80) NOT NULL,
    fecha_registro           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    salud_json               JSON NOT NULL,
    CONSTRAINT pk_usuario_test PRIMARY KEY (id_usuario_test),
    CONSTRAINT uq_usuario_test_codigo UNIQUE (codigo_usuario_test),
    CONSTRAINT uq_usuario_test_correo UNIQUE (correo)
);

-- =========================================================
-- 3. FUNCIÓN GENERADORA DE REGISTROS MASIVOS
-- Cada registro incluirá un JSON de salud con:
-- presión_sanguinea
-- temperatura_corporal
-- grupo_sanguineo
-- nivel_azucar
-- fecha_hora_medicion
-- =========================================================

CREATE OR REPLACE FUNCTION public.fn_generar_usuario_test(p_total BIGINT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO public.usuario_test (
        codigo_usuario_test,
        nombres,
        apellidos,
        correo,
        ciudad,
        fecha_registro,
        salud_json
    )
    SELECT
        'UT' || LPAD(gs::text, 10, '0')                                                   AS codigo_usuario_test,
        'nombre_test_' || gs                                                              AS nombres,
        'apellido_test_' || gs                                                            AS apellidos,
        'usuario_test_' || gs || '@iot.edu.co'                                            AS correo,
        CASE
            WHEN gs % 5 = 0 THEN 'Bogota'
            WHEN gs % 5 = 1 THEN 'Medellin'
            WHEN gs % 5 = 2 THEN 'Cali'
            WHEN gs % 5 = 3 THEN 'Barranquilla'
            ELSE 'Bucaramanga'
        END                                                                               AS ciudad,
        CURRENT_TIMESTAMP - ((gs % 1000) * INTERVAL '1 minute')                           AS fecha_registro,
        json_build_object(
            'presion_sanguinea',
            CASE
                WHEN gs % 4 = 0 THEN '120/80'
                WHEN gs % 4 = 1 THEN '130/85'
                WHEN gs % 4 = 2 THEN '110/70'
                ELSE '140/90'
            END,
            'temperatura_corporal',
            ROUND((36.0 + ((gs % 20) * 0.1))::numeric, 1),
            'grupo_sanguineo',
            CASE
                WHEN gs % 8 = 0 THEN 'A+'
                WHEN gs % 8 = 1 THEN 'A-'
                WHEN gs % 8 = 2 THEN 'B+'
                WHEN gs % 8 = 3 THEN 'B-'
                WHEN gs % 8 = 4 THEN 'AB+'
                WHEN gs % 8 = 5 THEN 'AB-'
                WHEN gs % 8 = 6 THEN 'O+'
                ELSE 'O-'
            END,
            'nivel_azucar',
            70 + (gs % 90),
            'fecha_hora_medicion',
            to_char(CURRENT_TIMESTAMP - ((gs % 5000) * INTERVAL '1 second'), 'YYYY-MM-DD HH24:MI:SS')
        )                                                                                 AS salud_json
    FROM generate_series(1, p_total) AS gs;
END;
$$;

-- =========================================================
-- 4. CONSULTA DE LECTURA PARA MEDIR RENDIMIENTO
-- Consulta simple de agregación sobre el JSON
-- =========================================================

-- La consulta de lectura que se repetirá es:
-- cantidad de usuarios por grupo sanguíneo

-- =========================================================
-- 5. SIMULACIÓN 1 - 1.000 REGISTROS
-- =========================================================

EXPLAIN ANALYZE
SELECT public.fn_generar_usuario_test(1000);

EXPLAIN ANALYZE
SELECT
    salud_json ->> 'grupo_sanguineo'                              AS grupo_sanguineo,
    COUNT(*)                                                      AS total_registros
FROM public.usuario_test
GROUP BY
    salud_json ->> 'grupo_sanguineo'
ORDER BY
    total_registros DESC;

SELECT ROUND(pg_total_relation_size('public.usuario_test') / 1024.0 / 1024.0, 2) AS tamano_mb_simulacion_1000;

TRUNCATE TABLE public.usuario_test RESTART IDENTITY;

-- =========================================================
-- 6. SIMULACIÓN 2 - 10.000 REGISTROS
-- =========================================================

EXPLAIN ANALYZE
SELECT public.fn_generar_usuario_test(10000);

EXPLAIN ANALYZE
SELECT
    salud_json ->> 'grupo_sanguineo'                              AS grupo_sanguineo,
    COUNT(*)                                                      AS total_registros
FROM public.usuario_test
GROUP BY
    salud_json ->> 'grupo_sanguineo'
ORDER BY
    total_registros DESC;

SELECT ROUND(pg_total_relation_size('public.usuario_test') / 1024.0 / 1024.0, 2) AS tamano_mb_simulacion_10000;

TRUNCATE TABLE public.usuario_test RESTART IDENTITY;

-- =========================================================
-- 7. SIMULACIÓN 3 - 100.000 REGISTROS
-- =========================================================

EXPLAIN ANALYZE
SELECT public.fn_generar_usuario_test(100000);

EXPLAIN ANALYZE
SELECT
    salud_json ->> 'grupo_sanguineo'                              AS grupo_sanguineo,
    COUNT(*)                                                      AS total_registros
FROM public.usuario_test
GROUP BY
    salud_json ->> 'grupo_sanguineo'
ORDER BY
    total_registros DESC;

SELECT ROUND(pg_total_relation_size('public.usuario_test') / 1024.0 / 1024.0, 2) AS tamano_mb_simulacion_100000;

TRUNCATE TABLE public.usuario_test RESTART IDENTITY;

-- =========================================================
-- 8. SIMULACIÓN 4 - 1.000.000 REGISTROS
-- =========================================================

EXPLAIN ANALYZE
SELECT public.fn_generar_usuario_test(1000000);

EXPLAIN ANALYZE
SELECT
    salud_json ->> 'grupo_sanguineo'                              AS grupo_sanguineo,
    COUNT(*)                                                      AS total_registros
FROM public.usuario_test
GROUP BY
    salud_json ->> 'grupo_sanguineo'
ORDER BY
    total_registros DESC;

SELECT ROUND(pg_total_relation_size('public.usuario_test') / 1024.0 / 1024.0, 2) AS tamano_mb_simulacion_1000000;

TRUNCATE TABLE public.usuario_test RESTART IDENTITY;

-- =========================================================
-- 9. SIMULACIÓN 5 - 10.000.000 REGISTROS
-- =========================================================

EXPLAIN ANALYZE
SELECT public.fn_generar_usuario_test(10000000);

EXPLAIN ANALYZE
SELECT
    salud_json ->> 'grupo_sanguineo'                              AS grupo_sanguineo,
    COUNT(*)                                                      AS total_registros
FROM public.usuario_test
GROUP BY
    salud_json ->> 'grupo_sanguineo'
ORDER BY
    total_registros DESC;

SELECT ROUND(pg_total_relation_size('public.usuario_test') / 1024.0 / 1024.0, 2) AS tamano_mb_simulacion_10000000;

TRUNCATE TABLE public.usuario_test RESTART IDENTITY;