-- =============================================================
-- EA1. Consultas SQL para responder las tres preguntas (MySQL)
-- Se ejecutan sobre las tablas de la base jardineria.
-- Criterio de venta completada: pedidos con estado 'Entregado'.
-- (Consultas tomadas del informe EA1_Grupo_ModeloEstrella_Jardineria.pdf)
-- =============================================================

-- 1. ¿Cuál es el producto más vendido? (mayor cantidad de unidades)
SELECT p.ID_producto, p.nombre,
 SUM(dp.cantidad) AS unidades_vendidas
FROM detalle_pedido dp
JOIN pedido pe ON pe.ID_pedido = dp.ID_pedido
JOIN producto p ON p.ID_producto = dp.ID_producto
WHERE pe.estado = 'Entregado'
GROUP BY p.ID_producto, p.nombre
ORDER BY unidades_vendidas DESC
LIMIT 1;

-- 2. ¿Qué categoría tiene más productos?
SELECT cp.Id_Categoria, cp.Desc_Categoria,
 COUNT(p.ID_producto) AS total_productos
FROM categoria_producto cp
JOIN producto p ON p.Categoria = cp.Id_Categoria
GROUP BY cp.Id_Categoria, cp.Desc_Categoria
ORDER BY total_productos DESC
LIMIT 1;

-- 3. ¿Qué año tiene más ventas? (por importe total)
SELECT YEAR(pe.fecha_pedido) AS anio,
 SUM(dp.cantidad * dp.precio_unidad) AS importe_total
FROM pedido pe
JOIN detalle_pedido dp ON dp.ID_pedido = pe.ID_pedido
WHERE pe.estado = 'Entregado'
GROUP BY YEAR(pe.fecha_pedido)
ORDER BY importe_total DESC
LIMIT 1;
