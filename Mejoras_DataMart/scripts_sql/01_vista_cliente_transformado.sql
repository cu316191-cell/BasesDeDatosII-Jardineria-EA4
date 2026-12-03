-- =============================================================
-- Mejora 01. Vista de clientes transformados (MySQL)
-- Retroalimentación de la EA3: agregar dim_cliente y corregir
-- tildes y países. Esta vista deja los clientes listos para la
-- nueva dimensión. Se puede ejecutar varias veces.
-- =============================================================
SET NAMES utf8mb4;

CREATE OR REPLACE VIEW staging_jardineria.v_cliente_transformado AS
SELECT
    s.id_cliente_bk,
    -- Tildes: se cambian las letras dañadas (por ejemplo "Ã³") por la letra correcta
    TRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(s.nombre_cliente,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')) AS nombre_cliente,
    TRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(s.ciudad,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')) AS ciudad,
    TRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(s.region,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á')) AS region,
    -- Países: un solo nombre por país, el que ya usa la tabla oficina de jardineria
    CASE TRIM(s.pais)
      WHEN 'Spain'          THEN 'España'
      WHEN 'USA'            THEN 'EEUU'
      WHEN 'France'         THEN 'Francia'
      WHEN 'United Kingdom' THEN 'Inglaterra'
      ELSE TRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(s.pais,'Ã¡','á'),'Ã©','é'),'Ã­','í'),'Ã³','ó'),'Ãº','ú'),'Ã±','ñ'),'Ã“','Ó'),'Ã ','á'))
    END AS pais,
    -- Vendedor: el representante de ventas asignado al cliente en jardineria
    c.ID_empleado_rep_ventas AS id_empleado_rep_bk,
    CONCAT(e.nombre, ' ', e.apellido1) AS representante_ventas
FROM staging_jardineria.stg_cliente AS s
LEFT JOIN jardineria.cliente AS c
       ON c.ID_cliente = s.id_cliente_bk
LEFT JOIN jardineria.empleado AS e
       ON e.ID_empleado = c.ID_empleado_rep_ventas;

-- Revisión
SELECT pais, COUNT(*) AS clientes
FROM staging_jardineria.v_cliente_transformado
GROUP BY pais ORDER BY pais;

SELECT region, COUNT(*) AS clientes
FROM staging_jardineria.v_cliente_transformado
GROUP BY region ORDER BY region;
