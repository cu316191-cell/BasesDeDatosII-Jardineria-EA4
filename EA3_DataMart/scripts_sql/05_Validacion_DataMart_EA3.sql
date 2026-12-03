
-- A. Limpieza de lineas: detalle origen, staging, hechos y cuarentena.
SELECT
  (SELECT COUNT(*) FROM jardineria.detalle_pedido) AS lineas_origen,
  (SELECT COUNT(*) FROM staging_jardineria.stg_ventas) AS lineas_staging,
  (SELECT COUNT(*) FROM dm_jardineria.hechos_ventas) AS lineas_hechos,
  (SELECT COUNT(*) FROM dm_jardineria.rechazo_ventas_etl) AS lineas_rechazadas_etl;

-- B. Reconciliacion de dimensiones.
SELECT
  (SELECT COUNT(*) FROM jardineria.producto) AS productos_origen,
  (SELECT COUNT(*) FROM staging_jardineria.stg_producto) AS productos_staging,
  (SELECT COUNT(*) FROM dm_jardineria.dim_producto) AS productos_dimension,
  (SELECT COUNT(*) FROM dm_jardineria.dim_tiempo) AS dias_dimension_tiempo;

-- C. Estados conservados en la tabla de hechos.
SELECT estado_pedido, COUNT(*) AS lineas,
       SUM(importe_venta) AS importe
FROM dm_jardineria.hechos_ventas
GROUP BY estado_pedido
ORDER BY estado_pedido;

-- D. Comprobar que no existen hechos sin dimension de producto o tiempo.
SELECT COUNT(*) AS hechos_sin_producto
FROM dm_jardineria.hechos_ventas h
LEFT JOIN dm_jardineria.dim_producto p ON p.sk_producto = h.sk_producto
WHERE p.sk_producto IS NULL;

SELECT COUNT(*) AS hechos_sin_fecha
FROM dm_jardineria.hechos_ventas h
LEFT JOIN dm_jardineria.dim_tiempo t ON t.sk_tiempo = h.sk_tiempo
WHERE t.sk_tiempo IS NULL;

-- E. Buscar claves naturales repetidas en los hechos (debe devolver cero filas).
SELECT id_pedido_bk, codigo_producto_bk, COUNT(*) AS repeticiones
FROM dm_jardineria.hechos_ventas
GROUP BY id_pedido_bk, codigo_producto_bk
HAVING COUNT(*) > 1;

-- F. Pregunta 1: producto mas vendido por unidades (solo pedidos Entregado).
SELECT p.codigo_producto_bk, p.nombre,
       SUM(h.cantidad_vendida) AS unidades_vendidas
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_producto p ON p.sk_producto = h.sk_producto
WHERE h.estado_pedido = 'Entregado'
GROUP BY p.codigo_producto_bk, p.nombre
ORDER BY unidades_vendidas DESC
LIMIT 1;

-- G. Pregunta 2: categoria con mas productos.
SELECT categoria, COUNT(*) AS total_productos
FROM dm_jardineria.dim_producto
GROUP BY categoria
ORDER BY total_productos DESC
LIMIT 1;

-- H. Pregunta 3: ano con mayor importe de ventas completadas.
SELECT t.anio, SUM(h.importe_venta) AS importe_total
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_tiempo t ON t.sk_tiempo = h.sk_tiempo
WHERE h.estado_pedido = 'Entregado'
GROUP BY t.anio
ORDER BY importe_total DESC
LIMIT 1;

-- I. Comparacion metodologica: total por ano incluyendo todos los estados.
-- Se muestra para explicar por que el resultado puede diferir de EA2.
SELECT t.anio, h.estado_pedido, SUM(h.importe_venta) AS importe_total
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_tiempo t ON t.sk_tiempo = h.sk_tiempo
GROUP BY t.anio, h.estado_pedido
ORDER BY t.anio, h.estado_pedido;

-- J. Auditoria de dimensiones descriptivas: valores originales y normalizados.
SELECT dimensiones_original, dimensiones_estandarizadas, COUNT(*) AS productos
FROM dm_jardineria.dim_producto
GROUP BY dimensiones_original, dimensiones_estandarizadas
ORDER BY productos DESC
LIMIT 30;

-- K. Conteo de fechas: debe ser continuo entre minimo y maximo.
SELECT MIN(fecha) AS fecha_inicial, MAX(fecha) AS fecha_final,
       COUNT(*) AS dias_calendario,
       DATEDIFF(MAX(fecha), MIN(fecha)) + 1 AS dias_esperados
FROM dm_jardineria.dim_tiempo;

-- FIN VALIDACION
