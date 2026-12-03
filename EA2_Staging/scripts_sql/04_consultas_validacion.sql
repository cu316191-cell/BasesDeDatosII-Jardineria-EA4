-- =============================================================
-- 04. Consulta de revisión sobre staging_jardineria
-- Muestra en una sola tabla las filas cargadas y las respuestas
-- a las tres preguntas del modelo estrella.
-- =============================================================
USE staging_jardineria;

SELECT 'Filas en stg_producto' AS revision, '-' AS resultado, CAST(COUNT(*) AS CHAR) AS valor FROM stg_producto
UNION ALL
SELECT 'Filas en stg_cliente', '-', CAST(COUNT(*) AS CHAR) FROM stg_cliente
UNION ALL
SELECT 'Filas en stg_tiempo', '-', CAST(COUNT(*) AS CHAR) FROM stg_tiempo
UNION ALL
SELECT 'Filas en stg_ventas', '-', CAST(COUNT(*) AS CHAR) FROM stg_ventas
UNION ALL
-- Producto más vendido (por unidades)
SELECT 'Producto más vendido (unidades)', a.nombre, CAST(a.unidades AS CHAR)
FROM (SELECT pr.nombre, SUM(v.cantidad) AS unidades
      FROM stg_ventas AS v
      INNER JOIN stg_producto AS pr ON pr.codigo_producto_bk = v.codigo_producto_bk
      GROUP BY pr.nombre
      ORDER BY unidades DESC
      LIMIT 1) AS a
UNION ALL
-- Categoría con más productos
SELECT 'Categoría con más productos', b.categoria, CAST(b.cantidad AS CHAR)
FROM (SELECT categoria, COUNT(*) AS cantidad
      FROM stg_producto
      GROUP BY categoria
      ORDER BY cantidad DESC
      LIMIT 1) AS b
UNION ALL
-- Año con más ventas (en dinero)
SELECT 'Año con más ventas (dinero)', CAST(c.anio AS CHAR), CAST(c.total AS CHAR)
FROM (SELECT t.anio, SUM(v.total_venta) AS total
      FROM stg_ventas AS v
      INNER JOIN stg_tiempo AS t ON t.id_fecha = v.id_fecha
      GROUP BY t.anio
      ORDER BY total DESC
      LIMIT 1) AS c;
