
ALTER TABLE staging_jardineria.stg_producto
  ADD COLUMN id_categoria_bk INT NULL AFTER codigo_producto_bk,
  ADD COLUMN dimensiones_original VARCHAR(25) NULL AFTER categoria,
  ADD COLUMN descripcion TEXT NULL AFTER proveedor,
  ADD COLUMN cantidad_en_stock SMALLINT NULL AFTER descripcion;

-- Recuperar los atributos faltantes desde la fuente, usando la BK del producto.
UPDATE staging_jardineria.stg_producto AS s
INNER JOIN jardineria.producto AS p
        ON p.ID_producto = s.codigo_producto_bk
SET s.id_categoria_bk = p.Categoria,
    s.dimensiones_original = p.dimensiones,
    s.descripcion = p.descripcion,
    s.cantidad_en_stock = p.cantidad_en_stock;

-- Conservar tambien el numero de linea original para facilitar trazabilidad.
ALTER TABLE staging_jardineria.stg_ventas
  ADD COLUMN numero_linea SMALLINT NULL AFTER id_fecha;

UPDATE staging_jardineria.stg_ventas AS s
INNER JOIN jardineria.detalle_pedido AS d
        ON d.ID_pedido = s.id_pedido_bk
       AND d.ID_producto = s.codigo_producto_bk
SET s.numero_linea = d.numero_linea;

-- Controles posteriores a la ampliacion: deben aparecer 276 filas con categoria,
-- dimensiones originales (pueden ser NULL/vacias) y numero_linea de detalle.
SELECT COUNT(*) AS productos_staging,
       SUM(id_categoria_bk IS NOT NULL) AS productos_con_categoria_bk,
       SUM(dimensiones_original IS NOT NULL) AS productos_con_dimensiones_no_nulas
FROM staging_jardineria.stg_producto;

SELECT COUNT(*) AS ventas_staging,
       SUM(numero_linea IS NOT NULL) AS ventas_con_numero_linea,
       SUM(numero_linea IS NULL) AS ventas_sin_numero_linea
FROM staging_jardineria.stg_ventas;

-- FIN. No ejecutar este archivo por segunda vez: los campos ya existirian.
