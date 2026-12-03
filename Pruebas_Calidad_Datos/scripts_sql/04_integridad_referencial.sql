-- =============================================================
-- Prueba 04. Integridad referencial: datos huérfanos (MySQL)
-- Revisa que cada venta apunte a un producto, un cliente y una
-- fecha que sí existan. Lo esperado es 0.
-- =============================================================
SET NAMES utf8mb4;

SELECT '4.1 Ventas con producto que no existe en stg_producto' AS prueba,
       COUNT(*) AS filas_con_problema
FROM staging_jardineria.stg_ventas v
WHERE NOT EXISTS (SELECT 1 FROM staging_jardineria.stg_producto p
                  WHERE p.codigo_producto_bk = v.codigo_producto_bk)
UNION ALL
SELECT '4.2 Ventas con cliente que no existe en stg_cliente', COUNT(*)
FROM staging_jardineria.stg_ventas v
WHERE NOT EXISTS (SELECT 1 FROM staging_jardineria.stg_cliente c
                  WHERE c.id_cliente_bk = v.id_cliente_bk)
UNION ALL
SELECT '4.3 Ventas con fecha que no existe en stg_tiempo', COUNT(*)
FROM staging_jardineria.stg_ventas v
WHERE NOT EXISTS (SELECT 1 FROM staging_jardineria.stg_tiempo t
                  WHERE t.id_fecha = v.id_fecha)
UNION ALL
SELECT '4.4 Productos del origen con categoría que no existe', COUNT(*)
FROM jardineria.producto p
WHERE NOT EXISTS (SELECT 1 FROM jardineria.categoria_producto c
                  WHERE c.Id_Categoria = p.Categoria)
UNION ALL
SELECT '4.5 Pedidos del origen sin ningún producto', COUNT(*)
FROM jardineria.pedido p
WHERE NOT EXISTS (SELECT 1 FROM jardineria.detalle_pedido d
                  WHERE d.ID_pedido = p.ID_pedido);

-- Lista de los pedidos que no tienen productos
SELECT p.ID_pedido, p.fecha_pedido, p.estado, p.ID_cliente
FROM jardineria.pedido p
WHERE NOT EXISTS (SELECT 1 FROM jardineria.detalle_pedido d
                  WHERE d.ID_pedido = p.ID_pedido)
ORDER BY p.ID_pedido;
