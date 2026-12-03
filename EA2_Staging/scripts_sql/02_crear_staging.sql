-- =============================================================
-- 02. Creación de la base de datos staging_jardineria (MySQL)
-- Tablas de paso para el modelo estrella de ventas.
-- Cada tabla guarda la llave de negocio (BK) que viene de jardineria.
-- =============================================================
SET NAMES utf8mb4;
DROP DATABASE IF EXISTS staging_jardineria;
CREATE DATABASE staging_jardineria CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE staging_jardineria;

CREATE TABLE stg_producto (
  codigo_producto_bk VARCHAR(15)   NOT NULL,  -- BK: producto.ID_producto
  nombre             VARCHAR(70)   NOT NULL,
  categoria          VARCHAR(50)   NOT NULL,
  proveedor          VARCHAR(50)   NULL,
  precio_venta       DECIMAL(15,2) NOT NULL,
  fecha_carga        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_cliente (
  id_cliente_bk      INT           NOT NULL,  -- BK: cliente.ID_cliente
  nombre_cliente     VARCHAR(50)   NOT NULL,
  ciudad             VARCHAR(50)   NOT NULL,
  region             VARCHAR(50)   NOT NULL,
  pais               VARCHAR(50)   NOT NULL,
  fecha_carga        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_tiempo (
  id_fecha           INT           NOT NULL,  -- BK: pedido.fecha_pedido (AAAAMMDD)
  fecha              DATE          NOT NULL,
  dia                INT           NOT NULL,
  mes                INT           NOT NULL,
  nombre_mes         VARCHAR(15)   NOT NULL,
  trimestre          INT           NOT NULL,
  anio               INT           NOT NULL,
  fecha_carga        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stg_ventas (
  id_pedido_bk       INT           NOT NULL,  -- BK: detalle_pedido.ID_pedido
  codigo_producto_bk VARCHAR(15)   NOT NULL,  -- BK: detalle_pedido.ID_producto
  id_cliente_bk      INT           NOT NULL,  -- pedido.ID_cliente
  id_fecha           INT           NOT NULL,  -- pedido.fecha_pedido
  estado             VARCHAR(15)   NOT NULL,
  cantidad           INT           NOT NULL,
  precio_unidad      DECIMAL(15,2) NOT NULL,
  total_venta        DECIMAL(15,2) NOT NULL,
  fecha_carga        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);
