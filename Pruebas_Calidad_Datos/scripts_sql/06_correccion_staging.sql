-- =============================================================
-- 06. Corrección de los problemas encontrados (MySQL)
-- 1) Letras con tilde dañadas.  2) Países escritos de dos formas.
-- Solo se corrige en staging_jardineria. La base jardineria
-- (la de la empresa) no se toca.
-- =============================================================
SET NAMES utf8mb4;
USE staging_jardineria;
SET SQL_SAFE_UPDATES = 0;   -- MySQL Workbench bloquea UPDATE sin llave si no se apaga

-- 1. Letras dañadas: se cambia cada letra mal guardada por la correcta
--    (por ejemplo "Ã³" por "ó" y "Ã“" por "Ó").
UPDATE stg_cliente
SET nombre_cliente = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(nombre_cliente,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    ciudad         = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(ciudad,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    region         = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(region,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    pais           = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(pais,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')
WHERE CONCAT_WS('|', nombre_cliente, ciudad, region, pais) COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE stg_producto
SET nombre    = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(nombre,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    categoria = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(categoria,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'),
    proveedor = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(proveedor,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')
WHERE CONCAT_WS('|', nombre, categoria, proveedor) COLLATE utf8mb4_bin LIKE '%Ã%';

-- 2. Países con un solo nombre. Se usan los nombres que ya tiene la tabla
--    oficina de la base jardineria (España, EEUU, Francia, Inglaterra, Australia).
UPDATE stg_cliente
SET pais = CASE pais
             WHEN 'Spain'          THEN 'España'
             WHEN 'USA'            THEN 'EEUU'
             WHEN 'France'         THEN 'Francia'
             WHEN 'United Kingdom' THEN 'Inglaterra'
             ELSE pais
           END
WHERE pais IN ('Spain', 'USA', 'France', 'United Kingdom');

SET SQL_SAFE_UPDATES = 1;

-- Revisión: después del arreglo no debe quedar ningún texto dañado
SELECT 'Textos dañados que quedan en staging' AS revision, COUNT(*) AS filas
FROM (SELECT CONCAT_WS('|', nombre_cliente, ciudad, region, pais) AS t FROM stg_cliente
      UNION ALL
      SELECT CONCAT_WS('|', nombre, categoria, proveedor) FROM stg_producto) AS x
WHERE t COLLATE utf8mb4_bin LIKE '%Ã%';

SELECT 'Clientes con país distinto a los de la tabla oficina' AS revision, COUNT(*) AS filas
FROM stg_cliente
WHERE pais NOT IN (SELECT DISTINCT pais FROM jardineria.oficina);

SELECT pais, COUNT(*) AS clientes FROM stg_cliente GROUP BY pais ORDER BY pais;
SELECT codigo_producto_bk, nombre FROM stg_producto WHERE codigo_producto_bk = 'OR-144';
