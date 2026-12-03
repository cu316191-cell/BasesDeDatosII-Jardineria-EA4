-- =============================================================
-- Prueba 07. Calidad del Data Mart dm_jardineria (MySQL)
-- Se ejecuta después de la EA3 y de las mejoras (carpeta Mejoras_DataMart).
-- Lo esperado: conteos iguales y 0 en las demás pruebas.
-- =============================================================
SET NAMES utf8mb4;

-- A. Conteos: staging contra Data Mart
SELECT prueba, staging, data_mart,
       IF(staging = data_mart, 'OK', 'REVISAR') AS estado
FROM (
SELECT '7.1 Productos' AS prueba,
       (SELECT COUNT(*) FROM staging_jardineria.stg_producto) AS staging,
       (SELECT COUNT(*) FROM dm_jardineria.dim_producto) AS data_mart
UNION ALL
SELECT '7.2 Clientes',
       (SELECT COUNT(*) FROM staging_jardineria.stg_cliente),
       (SELECT COUNT(*) FROM dm_jardineria.dim_cliente)
UNION ALL
SELECT '7.3 Líneas de venta',
       (SELECT COUNT(*) FROM staging_jardineria.stg_ventas),
       (SELECT COUNT(*) FROM dm_jardineria.hechos_ventas)
UNION ALL
SELECT '7.4 Unidades vendidas',
       (SELECT SUM(cantidad) FROM staging_jardineria.stg_ventas),
       (SELECT SUM(cantidad_vendida) FROM dm_jardineria.hechos_ventas)
) AS conteos;

SELECT '7.5 Dinero vendido' AS prueba,
       (SELECT SUM(total_venta) FROM staging_jardineria.stg_ventas) AS staging,
       (SELECT SUM(importe_venta) FROM dm_jardineria.hechos_ventas) AS data_mart,
       IF((SELECT SUM(total_venta) FROM staging_jardineria.stg_ventas)
          = (SELECT SUM(importe_venta) FROM dm_jardineria.hechos_ventas), 'OK', 'REVISAR') AS estado;

-- B. Problemas: lo esperado es 0 en todas
SELECT '7.6 Ventas en cuarentena (rechazo_ventas_etl)' AS prueba, COUNT(*) AS filas_con_problema
FROM dm_jardineria.rechazo_ventas_etl
UNION ALL
SELECT '7.7 Ventas sin producto', COUNT(*)
FROM dm_jardineria.hechos_ventas h
WHERE NOT EXISTS (SELECT 1 FROM dm_jardineria.dim_producto p WHERE p.sk_producto = h.sk_producto)
UNION ALL
SELECT '7.8 Ventas sin fecha', COUNT(*)
FROM dm_jardineria.hechos_ventas h
WHERE NOT EXISTS (SELECT 1 FROM dm_jardineria.dim_tiempo t WHERE t.sk_tiempo = h.sk_tiempo)
UNION ALL
SELECT '7.9 Ventas sin cliente', COUNT(*)
FROM dm_jardineria.hechos_ventas h
WHERE h.sk_cliente IS NULL
   OR NOT EXISTS (SELECT 1 FROM dm_jardineria.dim_cliente c WHERE c.sk_cliente = h.sk_cliente)
UNION ALL
SELECT '7.10 Ventas repetidas (mismo pedido y producto)', COUNT(*)
FROM (SELECT id_pedido_bk, codigo_producto_bk FROM dm_jardineria.hechos_ventas
      GROUP BY id_pedido_bk, codigo_producto_bk HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT '7.11 Ventas con importe mal calculado', COUNT(*)
FROM dm_jardineria.hechos_ventas
WHERE importe_venta <> cantidad_vendida * precio_unitario
UNION ALL
SELECT '7.12 Ventas con un cliente distinto al del pedido original', COUNT(*)
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_cliente c ON c.sk_cliente = h.sk_cliente
INNER JOIN jardineria.pedido p ON p.ID_pedido = h.id_pedido_bk
WHERE c.id_cliente_bk <> p.ID_cliente
UNION ALL
SELECT '7.13 Días que faltan en el calendario (dim_tiempo)',
       (SELECT DATEDIFF(MAX(fecha), MIN(fecha)) + 1 - COUNT(*) FROM dm_jardineria.dim_tiempo)
UNION ALL
SELECT '7.14 Textos con tildes dañadas en dim_producto', COUNT(*)
FROM dm_jardineria.dim_producto
WHERE CONCAT_WS('|', nombre, categoria, proveedor, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%'
UNION ALL
SELECT '7.15 Textos con tildes dañadas en dim_cliente', COUNT(*)
FROM dm_jardineria.dim_cliente
WHERE CONCAT_WS('|', nombre_cliente, ciudad, region, pais) COLLATE utf8mb4_bin LIKE '%Ã%'
UNION ALL
SELECT '7.16 Clientes con país distinto a los de la tabla oficina', COUNT(*)
FROM dm_jardineria.dim_cliente
WHERE pais NOT IN (SELECT DISTINCT pais FROM jardineria.oficina);
