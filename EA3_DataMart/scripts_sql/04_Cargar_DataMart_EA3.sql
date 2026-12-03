

SET SESSION cte_max_recursion_depth = 5000;

START TRANSACTION;

-- Vaciar destino. Se elimina primero la tabla de hechos por sus FK.
DELETE FROM dm_jardineria.hechos_ventas;
DELETE FROM dm_jardineria.rechazo_ventas_etl;
DELETE FROM dm_jardineria.dim_producto;
DELETE FROM dm_jardineria.dim_tiempo;

-- 1. Cargar DIM_PRODUCTO desde la vista transformada.
INSERT INTO dm_jardineria.dim_producto
    (codigo_producto_bk, nombre, id_categoria_bk, categoria,
     dimensiones_original, dimensiones_estandarizadas, proveedor,
     descripcion, cantidad_en_stock, precio_venta)
SELECT
    codigo_producto_bk, nombre, id_categoria_bk, categoria,
    dimensiones_original, dimensiones_estandarizadas, proveedor,
    descripcion, cantidad_en_stock, precio_venta
FROM staging_jardineria.v_producto_transformado
WHERE codigo_producto_bk IS NOT NULL
  AND nombre IS NOT NULL
  AND id_categoria_bk IS NOT NULL
  AND categoria IS NOT NULL;

-- 2. Crear DIM_TIEMPO con una fila por cada dia entre la primera y ultima
-- fecha disponible. La recursividad se limita a 5000 iteraciones para que
-- el calendario de Jardineria (1371 dias segun el respaldo) no se interrumpa.
INSERT INTO dm_jardineria.dim_tiempo
    (fecha, dia_mes, dia_semana_num, nombre_dia,
     mes, nombre_mes, trimestre, anio)
WITH RECURSIVE rango AS (
    SELECT MIN(fecha) AS fecha_inicio, MAX(fecha) AS fecha_fin
    FROM staging_jardineria.stg_tiempo
), calendario AS (
    SELECT fecha_inicio AS fecha, fecha_fin
    FROM rango
    WHERE fecha_inicio IS NOT NULL
    UNION ALL
    SELECT DATE_ADD(fecha, INTERVAL 1 DAY), fecha_fin
    FROM calendario
    WHERE fecha < fecha_fin
)
SELECT
    fecha,
    DAY(fecha),
    WEEKDAY(fecha) + 1,
    CASE WEEKDAY(fecha)
      WHEN 0 THEN 'Lunes' WHEN 1 THEN 'Martes' WHEN 2 THEN 'Miercoles'
      WHEN 3 THEN 'Jueves' WHEN 4 THEN 'Viernes' WHEN 5 THEN 'Sabado'
      ELSE 'Domingo'
    END,
    MONTH(fecha),
    CASE MONTH(fecha)
      WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
      WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
      WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Septiembre'
      WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' ELSE 'Diciembre'
    END,
    QUARTER(fecha),
    YEAR(fecha)
FROM calendario;

-- 3. Enviar a cuarentena unicamente errores tecnicos de calidad ETL.
-- Los estados Pendiente y Rechazado son estados validos del pedido: se guardan
-- en HECHOS_VENTAS y no se confunden con errores de calidad.
INSERT INTO dm_jardineria.rechazo_ventas_etl
    (id_pedido_bk, codigo_producto_bk, id_cliente_bk, id_fecha,
     numero_linea, fecha_convertida, estado_pedido, cantidad,
     precio_unitario, motivo_rechazo)
SELECT
    id_pedido_bk, codigo_producto_bk, id_cliente_bk, id_fecha,
    numero_linea, fecha, estado, cantidad, precio_unidad, motivo_rechazo
FROM staging_jardineria.v_ventas_transformadas
WHERE motivo_rechazo IS NOT NULL;

-- 4. Cargar HECHOS_VENTAS: una fila por linea de detalle de pedido.
-- Se incluyen los tres estados para conservar el detalle completo; las
-- consultas de ventas completadas filtraran estado_pedido = 'Entregado'.
INSERT INTO dm_jardineria.hechos_ventas
    (id_pedido_bk, codigo_producto_bk, numero_linea,
     sk_producto, sk_tiempo, estado_pedido,
     cantidad_vendida, precio_unitario, importe_venta)
SELECT
    v.id_pedido_bk,
    v.codigo_producto_bk,
    v.numero_linea,
    p.sk_producto,
    t.sk_tiempo,
    v.estado,
    v.cantidad,
    v.precio_unidad,
    v.importe_venta
FROM staging_jardineria.v_ventas_transformadas AS v
INNER JOIN dm_jardineria.dim_producto AS p
        ON p.codigo_producto_bk = v.codigo_producto_bk
INNER JOIN dm_jardineria.dim_tiempo AS t
        ON t.fecha = v.fecha
WHERE v.motivo_rechazo IS NULL;

COMMIT;

-- Resumen de la carga
SELECT 'dim_producto' AS tabla, COUNT(*) AS registros FROM dm_jardineria.dim_producto
UNION ALL SELECT 'dim_tiempo', COUNT(*) FROM dm_jardineria.dim_tiempo
UNION ALL SELECT 'hechos_ventas', COUNT(*) FROM dm_jardineria.hechos_ventas
UNION ALL SELECT 'rechazo_ventas_etl', COUNT(*) FROM dm_jardineria.rechazo_ventas_etl;

-- FIN CARGA
