-- =============================================================
-- Mejora 03. Cargar DIM_CLIENTE y llenar sk_cliente en los hechos (MySQL)
-- Se puede ejecutar varias veces. Si se vuelve a correr el script
-- 04_Cargar_DataMart_EA3.sql, después hay que ejecutar este otra vez.
-- =============================================================
SET NAMES utf8mb4;
SET SQL_SAFE_UPDATES = 0;   -- MySQL Workbench bloquea UPDATE/DELETE sin llave si no se apaga

START TRANSACTION;

-- Vaciar: primero se suelta la relación de los hechos y luego la dimensión
UPDATE dm_jardineria.hechos_ventas SET sk_cliente = NULL;
DELETE FROM dm_jardineria.dim_cliente;

-- 1. Cargar DIM_CLIENTE desde la vista transformada
INSERT INTO dm_jardineria.dim_cliente
    (id_cliente_bk, nombre_cliente, ciudad, region, pais,
     id_empleado_rep_bk, representante_ventas)
SELECT id_cliente_bk, nombre_cliente, ciudad, region, pais,
       id_empleado_rep_bk, representante_ventas
FROM staging_jardineria.v_cliente_transformado;

-- 2. Poner a cada venta su cliente. Cada línea se ubica en staging por su
-- llave natural (pedido + producto), que trae el id del cliente.
UPDATE dm_jardineria.hechos_ventas AS h
INNER JOIN staging_jardineria.stg_ventas AS v
        ON v.id_pedido_bk = h.id_pedido_bk
       AND v.codigo_producto_bk = h.codigo_producto_bk
INNER JOIN dm_jardineria.dim_cliente AS d
        ON d.id_cliente_bk = v.id_cliente_bk
SET h.sk_cliente = d.sk_cliente;

COMMIT;
SET SQL_SAFE_UPDATES = 1;

-- Resumen de la carga
SELECT (SELECT COUNT(*) FROM dm_jardineria.dim_cliente) AS clientes_en_dimension,
       (SELECT COUNT(*) FROM dm_jardineria.hechos_ventas) AS ventas_en_hechos,
       (SELECT COUNT(*) FROM dm_jardineria.hechos_ventas WHERE sk_cliente IS NULL) AS ventas_sin_cliente;

-- FIN CARGA
