-- =============================================================
-- Mejora 05. Consultas que ahora se pueden hacer con DIM_CLIENTE (MySQL)
-- Solo pedidos con estado 'Entregado', igual que en la EA1 y la EA3.
-- =============================================================
SET NAMES utf8mb4;

-- 1. Los 5 clientes que más compraron
SELECT c.nombre_cliente, c.ciudad, c.pais,
       SUM(h.importe_venta) AS importe_total
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_cliente c ON c.sk_cliente = h.sk_cliente
WHERE h.estado_pedido = 'Entregado'
GROUP BY c.sk_cliente, c.nombre_cliente, c.ciudad, c.pais
ORDER BY importe_total DESC
LIMIT 5;

-- 2. Ventas por país
SELECT c.pais, COUNT(DISTINCT c.sk_cliente) AS clientes,
       SUM(h.importe_venta) AS importe_total
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_cliente c ON c.sk_cliente = h.sk_cliente
WHERE h.estado_pedido = 'Entregado'
GROUP BY c.pais
ORDER BY importe_total DESC;

-- 3. Ventas por vendedor (representante de ventas del cliente)
SELECT c.representante_ventas, COUNT(DISTINCT c.sk_cliente) AS clientes,
       SUM(h.importe_venta) AS importe_total
FROM dm_jardineria.hechos_ventas h
INNER JOIN dm_jardineria.dim_cliente c ON c.sk_cliente = h.sk_cliente
WHERE h.estado_pedido = 'Entregado'
GROUP BY c.representante_ventas
ORDER BY importe_total DESC;
