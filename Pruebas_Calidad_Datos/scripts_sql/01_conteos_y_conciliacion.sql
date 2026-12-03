-- =============================================================
-- Prueba 01. Conteos y conciliación (MySQL)
-- Compara la base de origen (jardineria) con la base staging
-- (staging_jardineria): las filas y los totales deben coincidir.
-- =============================================================
SET NAMES utf8mb4;

SELECT prueba, origen, staging,
       IF(origen = staging, 'OK', 'REVISAR') AS estado
FROM (
SELECT '1.1 Productos' AS prueba,
       (SELECT COUNT(*) FROM jardineria.producto) AS origen,
       (SELECT COUNT(*) FROM staging_jardineria.stg_producto) AS staging
UNION ALL
SELECT '1.2 Clientes',
       (SELECT COUNT(*) FROM jardineria.cliente),
       (SELECT COUNT(*) FROM staging_jardineria.stg_cliente)
UNION ALL
SELECT '1.3 Fechas de pedido distintas',
       (SELECT COUNT(DISTINCT fecha_pedido) FROM jardineria.pedido),
       (SELECT COUNT(*) FROM staging_jardineria.stg_tiempo)
UNION ALL
SELECT '1.4 Líneas de venta',
       (SELECT COUNT(*) FROM jardineria.detalle_pedido d
          INNER JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido),
       (SELECT COUNT(*) FROM staging_jardineria.stg_ventas)
) AS conteos;

SELECT prueba, origen, staging,
       IF(origen = staging, 'OK', 'REVISAR') AS estado
FROM (
SELECT '1.5 Unidades vendidas (suma)' AS prueba,
       (SELECT SUM(d.cantidad) FROM jardineria.detalle_pedido d
          INNER JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido) AS origen,
       (SELECT SUM(cantidad) FROM staging_jardineria.stg_ventas) AS staging
UNION ALL
SELECT '1.6 Dinero vendido (suma)',
       (SELECT SUM(d.cantidad * d.precio_unidad) FROM jardineria.detalle_pedido d
          INNER JOIN jardineria.pedido p ON p.ID_pedido = d.ID_pedido),
       (SELECT SUM(total_venta) FROM staging_jardineria.stg_ventas)
) AS totales;

-- Si "origen" y "staging" son iguales (estado OK), la carga está completa.
