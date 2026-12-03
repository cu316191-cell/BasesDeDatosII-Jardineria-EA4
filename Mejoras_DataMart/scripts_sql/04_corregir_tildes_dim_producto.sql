-- =============================================================
-- Mejora 04. Corregir tildes dañadas en DIM_PRODUCTO (MySQL)
-- Vienen de la base jardineria: "DECÃ“" (DECÓ) y "diÃ metro" (diámetro).
-- Se puede ejecutar varias veces. Si se vuelve a correr el script
-- 04_Cargar_DataMart_EA3.sql, después hay que ejecutar este otra vez.
-- =============================================================
SET NAMES utf8mb4;
SET SQL_SAFE_UPDATES = 0;

-- Productos con letras dañadas antes de corregir
SELECT codigo_producto_bk, nombre
FROM dm_jardineria.dim_producto
WHERE CONCAT_WS('|', nombre, categoria, proveedor, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE dm_jardineria.dim_producto
SET nombre      = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(nombre,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    categoria   = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(categoria,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    proveedor   = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(proveedor,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    descripcion = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(descripcion,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')
WHERE CONCAT_WS('|', nombre, categoria, proveedor, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%';

SET SQL_SAFE_UPDATES = 1;

-- Después de corregir: debe dar 0
SELECT COUNT(*) AS productos_con_tildes_danadas
FROM dm_jardineria.dim_producto
WHERE CONCAT_WS('|', nombre, categoria, proveedor, descripcion) COLLATE utf8mb4_bin LIKE '%Ã%';

SELECT codigo_producto_bk, nombre
FROM dm_jardineria.dim_producto
WHERE codigo_producto_bk IN ('OR-127', 'OR-144');
