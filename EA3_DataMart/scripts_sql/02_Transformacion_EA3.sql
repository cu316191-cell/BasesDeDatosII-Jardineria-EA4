
CREATE OR REPLACE VIEW staging_jardineria.v_producto_transformado AS
SELECT
    NULLIF(TRIM(codigo_producto_bk), '') AS codigo_producto_bk,
    NULLIF(REGEXP_REPLACE(TRIM(nombre), '[[:space:]]+', ' '), '') AS nombre,
    id_categoria_bk,
    NULLIF(TRIM(categoria), '') AS categoria,
    NULLIF(TRIM(dimensiones_original), '') AS dimensiones_original,
    CASE
      WHEN dimensiones_original IS NULL OR TRIM(dimensiones_original) = '' THEN NULL
      WHEN TRIM(dimensiones_original) REGEXP '^[0-9]+,[0-9]+$'
        THEN REPLACE(TRIM(dimensiones_original), ',', '.')
      ELSE REGEXP_REPLACE(TRIM(dimensiones_original), '[[:space:]]+', ' ')
    END AS dimensiones_estandarizadas,
    NULLIF(REGEXP_REPLACE(TRIM(proveedor), '[[:space:]]+', ' '), '') AS proveedor,
    NULLIF(TRIM(descripcion), '') AS descripcion,
    cantidad_en_stock,
    precio_venta
FROM staging_jardineria.stg_producto;

-- Vista 2: validar cada linea de venta sin perder registros que no encuentren
-- producto o fecha. LEFT JOIN permite etiquetar el problema en lugar de ocultarlo.
CREATE OR REPLACE VIEW staging_jardineria.v_ventas_transformadas AS
SELECT
    v.id_pedido_bk,
    v.codigo_producto_bk,
    v.id_cliente_bk,
    v.id_fecha,
    v.numero_linea,
    t.fecha,
    v.estado,
    v.cantidad,
    v.precio_unidad,
    CAST(v.cantidad * v.precio_unidad AS DECIMAL(15,2)) AS importe_venta,
    CASE
      WHEN t.fecha IS NULL THEN 'FECHA_NO_ENCONTRADA_EN_CALENDARIO'
      WHEN p.codigo_producto_bk IS NULL THEN 'PRODUCTO_NO_ENCONTRADO_EN_CATALOGO'
      WHEN v.numero_linea IS NULL THEN 'LINEA_ORIGEN_NO_ENCONTRADA'
      WHEN v.cantidad <= 0 THEN 'CANTIDAD_CERO_O_NEGATIVA'
      WHEN v.precio_unidad < 0 THEN 'PRECIO_NEGATIVO'
      WHEN v.estado NOT IN ('Entregado','Pendiente','Rechazado') THEN 'ESTADO_NO_RECONOCIDO'
      ELSE NULL
    END AS motivo_rechazo
FROM staging_jardineria.stg_ventas AS v
LEFT JOIN staging_jardineria.stg_tiempo AS t
       ON t.id_fecha = v.id_fecha
LEFT JOIN staging_jardineria.v_producto_transformado AS p
       ON p.codigo_producto_bk = v.codigo_producto_bk;

-- Revisar las transformaciones de producto.
SELECT codigo_producto_bk, nombre, categoria,
       dimensiones_original, dimensiones_estandarizadas
FROM staging_jardineria.v_producto_transformado
ORDER BY codigo_producto_bk
LIMIT 30;

-- Resumen de validacion de ventas. Los estados Pendiente y Rechazado son
-- estados de negocio validos; NO son errores ETL ni se envian a cuarentena.
SELECT
    COUNT(*) AS lineas_evaluadas,
    SUM(motivo_rechazo IS NULL) AS lineas_validas,
    SUM(motivo_rechazo IS NOT NULL) AS lineas_con_error_etl
FROM staging_jardineria.v_ventas_transformadas;

SELECT motivo_rechazo, COUNT(*) AS registros
FROM staging_jardineria.v_ventas_transformadas
GROUP BY motivo_rechazo
ORDER BY registros DESC;

-- FIN VISTAS
