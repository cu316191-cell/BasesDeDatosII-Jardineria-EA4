-- =============================================================
-- Prueba 05. Validez y consistencia (MySQL)
-- Revisa que los números, las fechas y los textos tengan sentido.
-- Lo esperado es 0 en cada prueba.
-- =============================================================
SET NAMES utf8mb4;

SELECT '5.1 Ventas con cantidad cero o negativa' AS prueba, COUNT(*) AS filas_con_problema
FROM staging_jardineria.stg_ventas WHERE cantidad <= 0
UNION ALL
SELECT '5.2 Ventas con precio cero o negativo', COUNT(*)
FROM staging_jardineria.stg_ventas WHERE precio_unidad <= 0
UNION ALL
SELECT '5.3 Ventas con total mal calculado (cantidad x precio)', COUNT(*)
FROM staging_jardineria.stg_ventas WHERE total_venta <> cantidad * precio_unidad
UNION ALL
SELECT '5.4 Productos con precio cero o negativo', COUNT(*)
FROM staging_jardineria.stg_producto WHERE precio_venta <= 0
UNION ALL
SELECT '5.5 Ventas con estado fuera de la lista (Entregado, Pendiente, Rechazado)', COUNT(*)
FROM staging_jardineria.stg_ventas WHERE estado NOT IN ('Entregado', 'Pendiente', 'Rechazado')
UNION ALL
SELECT '5.6 stg_tiempo: id_fecha no coincide con la fecha', COUNT(*)
FROM staging_jardineria.stg_tiempo
WHERE id_fecha <> YEAR(fecha) * 10000 + MONTH(fecha) * 100 + DAY(fecha)
UNION ALL
SELECT '5.7 stg_tiempo: día, mes, trimestre o año no coinciden con la fecha', COUNT(*)
FROM staging_jardineria.stg_tiempo
WHERE dia <> DAY(fecha) OR mes <> MONTH(fecha)
   OR trimestre <> QUARTER(fecha) OR anio <> YEAR(fecha)
UNION ALL
SELECT '5.8 Textos con letras dañadas (tildes mal guardadas) en staging', COUNT(*)
FROM (SELECT nombre_cliente AS t1, ciudad AS t2, region AS t3, pais AS t4
      FROM staging_jardineria.stg_cliente
      UNION ALL
      SELECT nombre, categoria, proveedor, ''
      FROM staging_jardineria.stg_producto) AS x
WHERE CONCAT_WS('|', t1, t2, t3, t4) COLLATE utf8mb4_bin LIKE '%Ã%'
UNION ALL
SELECT '5.9 Textos con letras dañadas en productos del origen', COUNT(*)
FROM jardineria.producto
WHERE CONCAT_WS('|', nombre, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
UNION ALL
SELECT '5.10 Pedidos con fecha esperada antes de la fecha del pedido', COUNT(*)
FROM jardineria.pedido WHERE fecha_esperada < fecha_pedido
UNION ALL
SELECT '5.11 Pedidos entregados antes de la fecha del pedido', COUNT(*)
FROM jardineria.pedido WHERE fecha_entrega < fecha_pedido
UNION ALL
SELECT '5.12 Pedidos "Entregado" sin fecha de entrega', COUNT(*)
FROM jardineria.pedido WHERE estado = 'Entregado' AND fecha_entrega IS NULL
UNION ALL
SELECT '5.13 Pedidos "Pendiente" que ya tienen fecha de entrega', COUNT(*)
FROM jardineria.pedido WHERE estado = 'Pendiente' AND fecha_entrega IS NOT NULL
UNION ALL
SELECT '5.14 Clientes en staging con un país escrito distinto al de la tabla oficina', COUNT(*)
FROM staging_jardineria.stg_cliente c
WHERE c.pais NOT IN (SELECT DISTINCT o.pais FROM jardineria.oficina o);

-- Países: en la tabla cliente están en inglés y en la tabla oficina en español
SELECT 'cliente (staging)' AS origen, pais, COUNT(*) AS filas
FROM staging_jardineria.stg_cliente GROUP BY pais
UNION ALL
SELECT 'oficina (jardineria)', pais, COUNT(*)
FROM jardineria.oficina GROUP BY pais
ORDER BY origen, pais;

-- Detalle de los textos dañados en staging
SELECT 'stg_cliente' AS tabla, CAST(id_cliente_bk AS CHAR) AS llave, region AS texto
FROM staging_jardineria.stg_cliente
WHERE CONCAT_WS('|', nombre_cliente, ciudad, region, pais) COLLATE utf8mb4_bin LIKE '%Ã%'
UNION ALL
SELECT 'stg_producto', codigo_producto_bk, nombre
FROM staging_jardineria.stg_producto
WHERE CONCAT_WS('|', nombre, categoria, proveedor) COLLATE utf8mb4_bin LIKE '%Ã%';

-- Detalle de los pedidos con fechas que no tienen sentido
SELECT ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega, estado
FROM jardineria.pedido
WHERE fecha_esperada < fecha_pedido
   OR fecha_entrega < fecha_pedido
   OR (estado = 'Entregado' AND fecha_entrega IS NULL)
ORDER BY ID_pedido;
