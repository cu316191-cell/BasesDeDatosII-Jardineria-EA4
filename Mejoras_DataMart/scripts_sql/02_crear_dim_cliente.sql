-- =============================================================
-- Mejora 02. Crear DIM_CLIENTE y unirla a HECHOS_VENTAS (MySQL)
-- EJECUTAR UNA SOLA VEZ: si se ejecuta otra vez, la columna
-- sk_cliente ya existe y el ALTER TABLE da error.
-- =============================================================
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS dm_jardineria.dim_cliente (
    sk_cliente           INT NOT NULL AUTO_INCREMENT,
    id_cliente_bk        INT NOT NULL,
    nombre_cliente       VARCHAR(50) NOT NULL,
    ciudad               VARCHAR(50) NOT NULL,
    region               VARCHAR(50) NOT NULL,
    pais                 VARCHAR(50) NOT NULL,
    id_empleado_rep_bk   INT NULL,
    representante_ventas VARCHAR(101) NULL,
    fecha_carga          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (sk_cliente),
    UNIQUE KEY uq_dim_cliente_bk (id_cliente_bk)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- La tabla de hechos recibe la llave del cliente
ALTER TABLE dm_jardineria.hechos_ventas
  ADD COLUMN sk_cliente INT NULL AFTER sk_producto,
  ADD KEY ix_hecho_cliente (sk_cliente),
  ADD CONSTRAINT fk_hechos_cliente FOREIGN KEY (sk_cliente)
      REFERENCES dm_jardineria.dim_cliente (sk_cliente);

-- FIN CREACIÓN
