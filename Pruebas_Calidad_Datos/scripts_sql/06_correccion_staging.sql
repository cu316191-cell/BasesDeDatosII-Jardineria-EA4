-- =============================================================
-- 06. Corrección de los problemas encontrados (MySQL)
-- 1) Letras con tilde dañadas.  2) Países escritos de dos formas.
-- Solo se corrige en staging_jardineria. La base jardineria
-- (la de la empresa) no se toca.
-- =============================================================
SET NAMES utf8mb4;
USE staging_jardineria;
SET SQL_SAFE_UPDATES = 0;   -- MySQL Workbench bloquea UPDATE sin llave si no se apaga

-- Arreglo de las letras dañadas (por ejemplo "Sin regiÃ³n" -> "Sin región").
-- El texto se guardó con la codificación equivocada; aquí se lee de nuevo
-- con la codificación correcta.
UPDATE stg_cliente
SET region = CONVERT(CAST(CONVERT(region USING latin1) AS BINARY) USING utf8mb4)
WHERE region COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE stg_cliente
SET nombre_cliente = CONVERT(CAST(CONVERT(nombre_cliente USING latin1) AS BINARY) USING utf8mb4)
WHERE nombre_cliente COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE stg_cliente
SET ciudad = CONVERT(CAST(CONVERT(ciudad USING latin1) AS BINARY) USING utf8mb4)
WHERE ciudad COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE stg_producto
SET nombre = CONVERT(CAST(CONVERT(nombre USING latin1) AS BINARY) USING utf8mb4)
WHERE nombre COLLATE utf8mb4_bin LIKE '%Ã%';

UPDATE stg_producto
SET proveedor = CONVERT(CAST(CONVERT(proveedor USING latin1) AS BINARY) USING utf8mb4)
WHERE proveedor COLLATE utf8mb4_bin LIKE '%Ã%';

-- Países con un solo nombre. Se usan los nombres que ya tiene la tabla
-- oficina de la base jardineria (España, EEUU, Francia, Inglaterra, Australia).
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
SELECT region, COUNT(*) AS clientes FROM stg_cliente GROUP BY region ORDER BY region;
SELECT codigo_producto_bk, nombre FROM stg_producto WHERE codigo_producto_bk = 'OR-144';
