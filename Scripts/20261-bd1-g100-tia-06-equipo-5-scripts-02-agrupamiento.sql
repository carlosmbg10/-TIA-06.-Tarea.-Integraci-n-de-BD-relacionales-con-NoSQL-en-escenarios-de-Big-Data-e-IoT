--
-- TIA-06
-- Script 02 - Consultas con agrupamientos y funciones de agregación
-- PostgreSQL - Red Social Pascualina
--

SET search_path TO public;

-- =========================================================
-- CONSULTA 1
-- Listar los grupos de usuarios con la cantidad de miembros
-- de cada grupo en orden alfabético.
-- Datos:
-- identificación del grupo, nombre del grupo,
-- fecha de creación del grupo, usuario creador del grupo,
-- cantidad de usuarios pertenecientes al grupo.
-- =========================================================

SELECT
    g.codigo_grupo                                      AS codigo_grupo,
    g.nombre_grupo                                      AS nombre_grupo,
    g.fecha_creacion                                    AS fecha_creacion_grupo,
    u.codigo_usuario                                    AS codigo_usuario_creador,
    u.nombres || ' ' || u.apellidos                     AS nombre_usuario_creador,
    COUNT(gu.id_usuario)                                AS cantidad_usuarios_pertenecientes
FROM public.grupo g
INNER JOIN public.usuario u
    ON u.id_usuario = g.id_usuario_creador
INNER JOIN public.grupo_usuarios gu
    ON gu.id_grupo = g.id_grupo
WHERE gu.estado_membresia = 'activo'
GROUP BY
    g.codigo_grupo,
    g.nombre_grupo,
    g.fecha_creacion,
    u.codigo_usuario,
    u.nombres,
    u.apellidos
ORDER BY
    g.nombre_grupo ASC;

-- =========================================================
-- CONSULTA 2
-- Listar los eventos con la cantidad de usuarios registrados.
-- Datos:
-- identificación del tipo de evento, nombre tipo de evento,
-- usuario promotor del evento, descripción del evento,
-- fecha del evento, cantidad de usuarios adscritos al evento.
-- Ordenado de mayor a menor fecha del evento.
-- =========================================================

SELECT
    et.id_evento_tipo                                   AS identificacion_tipo_evento,
    et.nombre_evento_tipo                               AS nombre_tipo_evento,
    up.codigo_usuario                                   AS codigo_usuario_promotor,
    up.nombres || ' ' || up.apellidos                   AS usuario_promotor_evento,
    e.descripcion_evento                                AS descripcion_evento,
    e.fecha_evento                                      AS fecha_evento,
    COUNT(eu.id_usuario_participante)                   AS cantidad_usuarios_adscritos
FROM public.evento e
INNER JOIN public.evento_tipo et
    ON et.id_evento_tipo = e.id_evento_tipo
INNER JOIN public.usuario up
    ON up.id_usuario = e.id_usuario_promotor
INNER JOIN public.evento_usuarios eu
    ON eu.id_evento = e.id_evento
WHERE eu.estado_participacion IN ('inscrito', 'confirmado', 'asistio')
GROUP BY
    et.id_evento_tipo,
    et.nombre_evento_tipo,
    up.codigo_usuario,
    up.nombres,
    up.apellidos,
    e.descripcion_evento,
    e.fecha_evento
ORDER BY
    e.fecha_evento DESC;

-- =========================================================
-- CONSULTA 3
-- Listar los tipos de servicio con la cantidad de usuarios
-- que se han servido.
-- Datos:
-- identificación del tipo de servicio, nombre tipo de servicio,
-- cantidad de usuarios que consumieron el tipo de servicio.
-- Ordenado de mayor a menor por cantidad de usuarios.
-- NOTA: Filtrar por los últimos 3 meses
-- =========================================================

SELECT
    st.id_servicio_tipo                                 AS identificacion_tipo_servicio,
    st.nombre_servicio_tipo                             AS nombre_tipo_servicio,
    COUNT(su.id_usuario_consumidor)                     AS cantidad_usuarios_consumieron
FROM public.servicio_tipo st
INNER JOIN public.servicio s
    ON s.id_servicio_tipo = st.id_servicio_tipo
INNER JOIN public.servicio_usuarios su
    ON su.id_servicio = s.id_servicio
WHERE su.fecha_consumo >= CURRENT_DATE - INTERVAL '3 months'
  AND su.estado_consumo IN ('confirmado', 'consumido')
GROUP BY
    st.id_servicio_tipo,
    st.nombre_servicio_tipo
ORDER BY
    cantidad_usuarios_consumieron DESC,
    st.nombre_servicio_tipo ASC;

-- =========================================================
-- CONSULTA 4
-- Listar los productos con mayor monto de venta del último mes
-- (filtrar en WHERE por rango de fechas).
-- Datos:
-- nombre tipo de producto, nombre producto, vendedor del producto,
-- suma del total vendido a los otros usuarios del producto.
-- Ordenado por el monto vendido de mayor a menor.
-- Debe seleccionar solamente los primeros 20 productos.
-- =========================================================

SELECT
    pt.nombre_producto_tipo                             AS nombre_tipo_producto,
    p.nombre_producto                                   AS nombre_producto,
    uv.nombres || ' ' || uv.apellidos                   AS vendedor_producto,
    SUM(pu.valor_pagado)                                AS monto_total_vendido
FROM public.producto_usuarios pu
INNER JOIN public.producto p
    ON p.id_producto = pu.id_producto
INNER JOIN public.producto_tipo pt
    ON pt.id_producto_tipo = p.id_producto_tipo
INNER JOIN public.usuario uv
    ON uv.id_usuario = p.id_usuario_vendedor
WHERE pu.fecha_compra >= CURRENT_DATE - INTERVAL '1 month'
GROUP BY
    pt.nombre_producto_tipo,
    p.nombre_producto,
    uv.nombres,
    uv.apellidos
ORDER BY
    monto_total_vendido DESC,
    p.nombre_producto ASC
LIMIT 20;

-- =========================================================
-- CONSULTA 5
-- Listar los tipos de productos con totales de venta
-- (todos los registros de la base de datos).
-- Datos:
-- nombre tipo de producto, total usuarios vendedores,
-- total usuarios compradores, monto total de ventas,
-- promedio del monto de venta de los productos,
-- monto venta máxima y monto venta mínima.
-- Ordenar por monto total de venta de mayor a menor.
-- =========================================================

SELECT
    pt.nombre_producto_tipo                             AS nombre_tipo_producto,
    COUNT(DISTINCT p.id_usuario_vendedor)               AS total_usuarios_vendedores,
    COUNT(DISTINCT pu.id_usuario_comprador)             AS total_usuarios_compradores,
    SUM(pu.valor_pagado)                                AS monto_total_ventas,
    AVG(pu.valor_pagado)                                AS promedio_monto_venta,
    MAX(pu.valor_pagado)                                AS monto_venta_maxima,
    MIN(pu.valor_pagado)                                AS monto_venta_minima
FROM public.producto_tipo pt
INNER JOIN public.producto p
    ON p.id_producto_tipo = pt.id_producto_tipo
INNER JOIN public.producto_usuarios pu
    ON pu.id_producto = p.id_producto
GROUP BY
    pt.nombre_producto_tipo
ORDER BY
    monto_total_ventas DESC,
    pt.nombre_producto_tipo ASC;

-- =========================================================
-- CONSULTA 6
-- Consulta relevante propuesta:
-- Categorías de grupo con actividad colaborativa significativa.
-- Requisitos:
-- 4 tablas, 3 JOIN, WHERE, GROUP BY, HAVING,
-- función de agregación.
--
-- Datos:
-- categoría del grupo, nombre del grupo, creador del grupo,
-- total de miembros activos, total de publicaciones realizadas
-- por miembros del grupo.
-- Criterio:
-- mostrar solo grupos con al menos 5 miembros activos y
-- al menos 3 publicaciones hechas por usuarios que pertenecen al grupo.
-- =========================================================

SELECT
    g.categoria_grupo                                   AS categoria_grupo,
    g.nombre_grupo                                      AS nombre_grupo,
    uc.codigo_usuario                                   AS codigo_usuario_creador,
    uc.nombres || ' ' || uc.apellidos                   AS nombre_usuario_creador,
    COUNT(DISTINCT gu.id_usuario)                       AS total_miembros_activos,
    COUNT(DISTINCT p.id_publicacion)                    AS total_publicaciones_miembros
FROM public.grupo g
INNER JOIN public.usuario uc
    ON uc.id_usuario = g.id_usuario_creador
INNER JOIN public.grupo_usuarios gu
    ON gu.id_grupo = g.id_grupo
INNER JOIN public.publicacion p
    ON p.id_usuario_publicador = gu.id_usuario
WHERE gu.estado_membresia = 'activo'
  AND p.estado_publicacion = 'activa'
GROUP BY
    g.categoria_grupo,
    g.nombre_grupo,
    uc.codigo_usuario,
    uc.nombres,
    uc.apellidos
HAVING COUNT(DISTINCT gu.id_usuario) >= 5
   AND COUNT(DISTINCT p.id_publicacion) >= 3
ORDER BY
    total_publicaciones_miembros DESC,
    total_miembros_activos DESC,
    g.nombre_grupo ASC;