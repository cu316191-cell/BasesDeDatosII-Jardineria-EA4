
SELECT VERSION() AS version_mysql, DATABASE() AS esquema_actual;

-- A. Conteos del origen
SELECT 'producto' AS tabla, COUNT(*) AS registros FROM jardineria.producto
UNION ALL SELECT 'categoria_producto', COUNT(*) FROM jardineria.categoria_producto
UNION ALL SELECT 'cliente', COUNT(*) FROM jardineria.cliente
UNION ALL SELECT 'pedido', COUNT(*) FROM jardineria.pedido
UNION ALL SELECT 'detalle_pedido', COUNT(*) FROM jardineria.detalle_pedido
UNION ALL SELECT 'pago', COUNT(*) FROM jardineria.pago;

-- B. Conteos del staging existente
SELECT 'stg_producto' AS tabla, COUNT(*) AS registros FROM staging_jardineria.stg_producto
UNION ALL SELECT 'stg_cliente', COUNT(*) FROM staging_jardineria.stg_cliente
UNION ALL SELECT 'stg_tiempo', COUNT(*) FROM staging_jardineria.stg_tiempo
UNION ALL SELECT 'stg_ventas', COUNT(*) FROM staging_jardineria.stg_ventas;

-- C. Distribucion de estados: pedidos y lineas de detalle
SELECT estado, COUNT(*) AS pedidos
FROM jardineria.pedido
GROUP BY estado
ORDER BY estado;

SELECT estado, COUNT(*) AS lineas_detalle,
       SUM(cantidad * precio_unidad) AS importe_lineas
FROM staging_jardineria.stg_ventas
GROUP BY estado
ORDER BY estado;

-- D. Periodo de fechas disponible
SELECT MIN(fecha_pedido) AS fecha_minima,
       MAX(fecha_pedido) AS fecha_maxima,
       COUNT(*) AS pedidos,
       COUNT(DISTINCT fecha_pedido) AS fechas_distintas,
       DATEDIFF(MAX(fecha_pedido), MIN(fecha_pedido)) + 1 AS dias_calendario
FROM jardineria.pedido;

-- E. Perfil de dimensiones del producto. No convertir rangos/fracciones a numero.
SELECT CASE
         WHEN dimensiones IS NULL OR TRIM(dimensiones) = '' THEN 'VACIA'
         WHEN TRIM(dimensiones) REGEXP '^[0-9]+,[0-9]+$' THEN 'DECIMAL_CON_COMA'
         WHEN TRIM(dimensiones) REGEXP '^[0-9]+[[:space:]]*-[[:space:]]*[0-9]+$' THEN 'RANGO'
         WHEN TRIM(dimensiones) REGEXP '^[0-9]+[[:space:]]*/[[:space:]]*[0-9]+$' THEN 'FRACCION_O_TALLA'
         WHEN LOWER(TRIM(dimensiones)) REGEXP '[a-z]' THEN 'TEXTO_DESCRIPTIVO'
         ELSE 'OTRO_FORMATO'
       END AS tipo_dimension,
       COUNT(*) AS productos
FROM jardineria.producto
GROUP BY tipo_dimension
ORDER BY productos DESC;

-- F. Productos con espacios sobrantes en el nombre
SELECT ID_producto, nombre,
       CONCAT('[', nombre, ']') AS nombre_visible
FROM jardineria.producto
WHERE nombre <> TRIM(nombre)
ORDER BY ID_producto;

-- G. Identidad de la linea de venta: PK natural compuesta pedido + producto
SELECT COUNT(*) AS lineas,
       COUNT(DISTINCT CONCAT(ID_pedido, '|', ID_producto)) AS llaves_compuestas_distintas
FROM jardineria.detalle_pedido;

-- H. Tipos y nombres reales de las columnas relevantes
SELECT TABLE_SCHEMA, TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_KEY
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA IN ('jardineria','staging_jardineria')
  AND TABLE_NAME IN ('producto','pedido','detalle_pedido','stg_producto','stg_ventas','stg_tiempo')
ORDER BY TABLE_SCHEMA, TABLE_NAME, ORDINAL_POSITION;

-- I. Categorias y cantidad real de productos por categoria
SELECT c.Id_Categoria, c.Desc_Categoria, COUNT(p.ID_producto) AS total_productos
FROM jardineria.categoria_producto c
LEFT JOIN jardineria.producto p ON p.Categoria = c.Id_Categoria
GROUP BY c.Id_Categoria, c.Desc_Categoria
ORDER BY total_productos DESC;

-- FIN AUDITORIA
