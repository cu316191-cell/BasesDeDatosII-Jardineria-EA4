-- =============================================================
-- Prueba 02. Completitud: datos vacíos (MySQL)
-- Cuenta las filas que tienen vacío (NULL o texto en blanco)
-- un dato que no debería faltar. Lo esperado es 0.
-- =============================================================
SET NAMES utf8mb4;
USE staging_jardineria;

SELECT '2.1 stg_producto: nombre, categoría o precio vacío' AS prueba,
       COUNT(*) AS filas_con_problema
FROM stg_producto
WHERE nombre IS NULL OR TRIM(nombre) = ''
   OR categoria IS NULL OR TRIM(categoria) = ''
   OR precio_venta IS NULL
UNION ALL
SELECT '2.2 stg_producto: proveedor vacío', COUNT(*)
FROM stg_producto
WHERE proveedor IS NULL OR TRIM(proveedor) = ''
UNION ALL
SELECT '2.3 stg_cliente: nombre o ciudad vacío', COUNT(*)
FROM stg_cliente
WHERE nombre_cliente IS NULL OR TRIM(nombre_cliente) = ''
   OR ciudad IS NULL OR TRIM(ciudad) = ''
UNION ALL
SELECT '2.4 stg_cliente: región vacía', COUNT(*)
FROM stg_cliente
WHERE region IS NULL OR TRIM(region) = ''
UNION ALL
SELECT '2.5 stg_cliente: país vacío', COUNT(*)
FROM stg_cliente
WHERE pais IS NULL OR TRIM(pais) = ''
UNION ALL
SELECT '2.6 stg_tiempo: algún dato de la fecha vacío', COUNT(*)
FROM stg_tiempo
WHERE fecha IS NULL OR dia IS NULL OR mes IS NULL
   OR nombre_mes IS NULL OR trimestre IS NULL OR anio IS NULL
UNION ALL
SELECT '2.7 stg_ventas: algún dato de la venta vacío', COUNT(*)
FROM stg_ventas
WHERE id_pedido_bk IS NULL OR codigo_producto_bk IS NULL
   OR id_cliente_bk IS NULL OR id_fecha IS NULL OR estado IS NULL
   OR cantidad IS NULL OR precio_unidad IS NULL OR total_venta IS NULL;

-- Clientes sin región o sin país en el origen. En la carga se marcan
-- como "Sin región" o "Sin país" para que no queden vacíos.
SELECT '2.8 Clientes del origen sin región' AS revision, COUNT(*) AS filas
FROM jardineria.cliente WHERE region IS NULL
UNION ALL
SELECT '2.9 Clientes del origen sin país', COUNT(*)
FROM jardineria.cliente WHERE pais IS NULL;
