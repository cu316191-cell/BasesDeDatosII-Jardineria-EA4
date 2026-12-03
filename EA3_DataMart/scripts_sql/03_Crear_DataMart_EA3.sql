

CREATE DATABASE IF NOT EXISTS dm_jardineria
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS dm_jardineria.dim_producto (
    sk_producto INT NOT NULL AUTO_INCREMENT,
    codigo_producto_bk VARCHAR(15) NOT NULL,
    nombre VARCHAR(70) NOT NULL,
    id_categoria_bk INT NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    dimensiones_original VARCHAR(25) NULL,
    dimensiones_estandarizadas VARCHAR(25) NULL,
    proveedor VARCHAR(50) NULL,
    descripcion TEXT NULL,
    cantidad_en_stock SMALLINT NULL,
    precio_venta DECIMAL(15,2) NOT NULL,
    fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (sk_producto),
    UNIQUE KEY uq_dim_producto_bk (codigo_producto_bk)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS dm_jardineria.dim_tiempo (
    sk_tiempo INT NOT NULL AUTO_INCREMENT,
    fecha DATE NOT NULL,
    dia_mes TINYINT NOT NULL,
    dia_semana_num TINYINT NOT NULL,
    nombre_dia VARCHAR(10) NOT NULL,
    mes TINYINT NOT NULL,
    nombre_mes VARCHAR(15) NOT NULL,
    trimestre TINYINT NOT NULL,
    anio SMALLINT NOT NULL,
    PRIMARY KEY (sk_tiempo),
    UNIQUE KEY uq_dim_tiempo_fecha (fecha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS dm_jardineria.hechos_ventas (
    sk_venta BIGINT NOT NULL AUTO_INCREMENT,
    id_pedido_bk INT NOT NULL,
    codigo_producto_bk VARCHAR(15) NOT NULL,
    numero_linea SMALLINT NOT NULL,
    sk_producto INT NOT NULL,
    sk_tiempo INT NOT NULL,
    estado_pedido VARCHAR(15) NOT NULL,
    cantidad_vendida INT NOT NULL,
    precio_unitario DECIMAL(15,2) NOT NULL,
    importe_venta DECIMAL(15,2) NOT NULL,
    fecha_carga DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (sk_venta),
    UNIQUE KEY uq_hecho_linea_origen (id_pedido_bk, codigo_producto_bk),
    KEY ix_hecho_producto (sk_producto),
    KEY ix_hecho_tiempo (sk_tiempo),
    CONSTRAINT fk_hechos_producto FOREIGN KEY (sk_producto)
      REFERENCES dm_jardineria.dim_producto (sk_producto),
    CONSTRAINT fk_hechos_tiempo FOREIGN KEY (sk_tiempo)
      REFERENCES dm_jardineria.dim_tiempo (sk_tiempo),
    CONSTRAINT chk_hechos_cantidad CHECK (cantidad_vendida > 0),
    CONSTRAINT chk_hechos_precio CHECK (precio_unitario >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS dm_jardineria.rechazo_ventas_etl (
    id_rechazo BIGINT NOT NULL AUTO_INCREMENT,
    id_pedido_bk INT NULL,
    codigo_producto_bk VARCHAR(15) NULL,
    id_cliente_bk INT NULL,
    id_fecha INT NULL,
    numero_linea SMALLINT NULL,
    fecha_convertida DATE NULL,
    estado_pedido VARCHAR(15) NULL,
    cantidad INT NULL,
    precio_unitario DECIMAL(15,2) NULL,
    motivo_rechazo VARCHAR(100) NOT NULL,
    fecha_rechazo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_rechazo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- FIN CREACION. No contiene DROP DATABASE ni elimina los esquemas anteriores.
