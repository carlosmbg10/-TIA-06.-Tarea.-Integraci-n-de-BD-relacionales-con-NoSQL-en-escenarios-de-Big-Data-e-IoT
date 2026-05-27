	--
-- TIA-06
-- Script 01 - Vista parametrizada con PREPARE y EXECUTE
-- PostgreSQL - Red Social Pascualina
--

SET search_path TO public;

-- =========================================================
-- ELIMINAR LA VISTA SI YA EXISTE
-- =========================================================

DROP VIEW IF EXISTS public.vw_resumen_grupos_param;

-- =========================================================
-- PASO 1. CREAR LA VISTA
-- Requisitos cumplidos en la vista:
-- - 3 tablas
-- - 2 JOIN
-- - más de 4 campos
-- =========================================================

CREATE VIEW public.vw_resumen_grupos_param AS
SELECT
    g.id_grupo                                        AS id_grupo,
    g.codigo_grupo                                    AS codigo_grupo,
    g.nombre_grupo                                    AS nombre_grupo,
    g.categoria_grupo                                 AS categoria_grupo,
    g.fecha_creacion                                  AS fecha_creacion_grupo,
    u.codigo_usuario                                  AS codigo_usuario_creador,
    u.nombres || ' ' || u.apellidos                   AS nombre_usuario_creador,
    gu.id_usuario                                     AS id_usuario_miembro,
    gu.estado_membresia                               AS estado_membresia
FROM public.grupo g
INNER JOIN public.usuario u
    ON u.id_usuario = g.id_usuario_creador
INNER JOIN public.grupo_usuarios gu
    ON gu.id_grupo = g.id_grupo;

-- =========================================================
-- PASO 2. PREPARAR LA CONSULTA PARAMETRIZADA
--
-- Parámetro $1 => categoría del grupo para el WHERE
-- Parámetro $2 => mínimo de miembros para el HAVING
--
-- Requisitos cumplidos:
-- - COUNT()
-- - WHERE con parámetro
-- - GROUP BY
-- - HAVING con parámetro
-- - ORDER BY
-- =========================================================

DEALLOCATE ALL;

PREPARE pr_consulta_grupos_por_categoria(VARCHAR, INTEGER) AS
SELECT
    v.id_grupo                                           AS id_grupo,
    v.codigo_grupo                                       AS codigo_grupo,
    v.nombre_grupo                                       AS nombre_grupo,
    v.categoria_grupo                                    AS categoria_grupo,
    v.fecha_creacion_grupo                               AS fecha_creacion_grupo,
    v.codigo_usuario_creador                             AS codigo_usuario_creador,
    v.nombre_usuario_creador                             AS nombre_usuario_creador,
    COUNT(v.id_usuario_miembro)                          AS cantidad_miembros_activos
FROM public.vw_resumen_grupos_param v
WHERE v.categoria_grupo = $1
  AND v.estado_membresia = 'activo'
GROUP BY
    v.id_grupo,
    v.codigo_grupo,
    v.nombre_grupo,
    v.categoria_grupo,
    v.fecha_creacion_grupo,
    v.codigo_usuario_creador,
    v.nombre_usuario_creador
HAVING COUNT(v.id_usuario_miembro) >= $2
ORDER BY
    cantidad_miembros_activos DESC,
    v.nombre_grupo ASC;

-- =========================================================
-- PASO 3. EJECUTAR LA CONSULTA CON DIFERENTES PARÁMETROS
-- Se requieren 3 EXECUTE diferentes
-- =========================================================

-- Consulta 1
EXECUTE pr_consulta_grupos_por_categoria('estudio', 5);

-- Consulta 2
EXECUTE pr_consulta_grupos_por_categoria('hackaton', 3);

-- Consulta 3
EXECUTE pr_consulta_grupos_por_categoria('interes_general', 2);

-- =========================================================
-- PASO 4. ANALIZAR EL RENDIMIENTO DE UNA EJECUCIÓN
-- =========================================================

EXPLAIN ANALYZE
EXECUTE pr_consulta_grupos_por_categoria('estudio', 5);