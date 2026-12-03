-- =============================================================
-- Prueba 03. Unicidad: datos repetidos (MySQL)
-- Cada llave de negocio (BK) debe aparecer una sola vez.
-- Lo esperado es 0 repetidos.
-- =============================================================
SET NAMES utf8mb4;
USE staging_jardineria;

SELECT '3.1 stg_producto: código repetido' AS prueba, COUNT(*) AS repetidos
FROM (SELECT codigo_producto_bk FROM stg_producto
      GROUP BY codigo_producto_bk HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT '3.2 stg_cliente: id de cliente repetido', COUNT(*)
FROM (SELECT id_cliente_bk FROM stg_cliente
      GROUP BY id_cliente_bk HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT '3.3 stg_tiempo: fecha repetida', COUNT(*)
FROM (SELECT id_fecha FROM stg_tiempo
      GROUP BY id_fecha HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT '3.4 stg_ventas: mismo producto dos veces en un pedido', COUNT(*)
FROM (SELECT id_pedido_bk, codigo_producto_bk FROM stg_ventas
      GROUP BY id_pedido_bk, codigo_producto_bk HAVING COUNT(*) > 1) AS x
UNION ALL
SELECT '3.5 stg_cliente: mismo cliente con dos id distintos', COUNT(*)
FROM (SELECT nombre_cliente, ciudad FROM stg_cliente
      GROUP BY nombre_cliente, ciudad HAVING COUNT(*) > 1) AS x;

-- Detalle de los clientes que se repiten con otro id
SELECT c.ID_cliente, c.nombre_cliente, c.telefono, c.linea_direccion1, c.ciudad,
       (SELECT COUNT(*) FROM jardineria.pedido p WHERE p.ID_cliente = c.ID_cliente) AS pedidos
FROM jardineria.cliente AS c
WHERE (c.nombre_cliente, c.ciudad) IN (SELECT nombre_cliente, ciudad FROM jardineria.cliente
                                       GROUP BY nombre_cliente, ciudad HAVING COUNT(*) > 1)
ORDER BY c.nombre_cliente, c.ID_cliente;
