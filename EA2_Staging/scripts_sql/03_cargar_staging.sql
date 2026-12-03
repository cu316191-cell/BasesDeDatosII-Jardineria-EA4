-- =============================================================
-- 03. Consultas de extracción y carga: jardineria -> staging_jardineria
-- Se pueden ejecutar varias veces: primero vacían las tablas.
-- =============================================================
USE staging_jardineria;

TRUNCATE TABLE stg_producto;
TRUNCATE TABLE stg_cliente;
TRUNCATE TABLE stg_tiempo;
TRUNCATE TABLE stg_ventas;

-- 1. Productos con el nombre de su categoría
INSERT INTO stg_producto (codigo_producto_bk, nombre, categoria, proveedor, precio_venta)
SELECT p.ID_producto,
       p.nombre,
       c.Desc_Categoria,
       p.proveedor,
       p.precio_venta
FROM jardineria.producto AS p
INNER JOIN jardineria.Categoria_producto AS c
        ON c.Id_Categoria = p.Categoria;

-- 2. Clientes (los datos vacíos se marcan para que no queden en NULL)
INSERT INTO stg_cliente (id_cliente_bk, nombre_cliente, ciudad, region, pais)
SELECT c.ID_cliente,
       c.nombre_cliente,
       c.ciudad,
       IFNULL(c.region, 'Sin región'),
       IFNULL(c.pais, 'Sin país')
FROM jardineria.cliente AS c;

-- 3. Fechas de los pedidos, separadas en día, mes, trimestre y año
INSERT INTO stg_tiempo (id_fecha, fecha, dia, mes, nombre_mes, trimestre, anio)
SELECT DISTINCT
       YEAR(p.fecha_pedido) * 10000 + MONTH(p.fecha_pedido) * 100 + DAY(p.fecha_pedido),
       p.fecha_pedido,
       DAY(p.fecha_pedido),
       MONTH(p.fecha_pedido),
       CASE MONTH(p.fecha_pedido)
            WHEN 1 THEN 'Enero'      WHEN 2 THEN 'Febrero'  WHEN 3 THEN 'Marzo'
            WHEN 4 THEN 'Abril'      WHEN 5 THEN 'Mayo'     WHEN 6 THEN 'Junio'
            WHEN 7 THEN 'Julio'      WHEN 8 THEN 'Agosto'   WHEN 9 THEN 'Septiembre'
            WHEN 10 THEN 'Octubre'   WHEN 11 THEN 'Noviembre' ELSE 'Diciembre'
       END,
       QUARTER(p.fecha_pedido),
       YEAR(p.fecha_pedido)
FROM jardineria.pedido AS p;

-- 4. Ventas: una fila por cada producto de cada pedido
INSERT INTO stg_ventas (id_pedido_bk, codigo_producto_bk, id_cliente_bk, id_fecha,
                        estado, cantidad, precio_unidad, total_venta)
SELECT d.ID_pedido,
       d.ID_producto,
       p.ID_cliente,
       YEAR(p.fecha_pedido) * 10000 + MONTH(p.fecha_pedido) * 100 + DAY(p.fecha_pedido),
       p.estado,
       d.cantidad,
       d.precio_unidad,
       d.cantidad * d.precio_unidad
FROM jardineria.detalle_pedido AS d
INNER JOIN jardineria.pedido AS p
        ON p.ID_pedido = d.ID_pedido;
