-- =====================================================================
-- Proyecto:    Sistema de Gestión de Ventas e Inventario
-- Empresa:     Prodisec (distribución de productos de consumo masivo)
-- Motor:       mySQL
-- Convención:  db_[nombre] / tbl_[entidad] / [entidad]_[atributo]
--              PK: [entidad]_id | Prefijos: pk_, fk_, uk_, idx_
--              Eliminación lógica mediante columna *_est ('A' Activo / 'I' Inactivo)
-- =====================================================================

DROP DATABASE IF EXISTS db_prodisec3;
CREATE DATABASE db_prodisec3 CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE db_prodisec3;

-- ---------------------------------------------------------------------
-- Tabla 1: tbl_usu (Gestión de Usuarios internos)
-- Vendedores y administradores que operan el sistema.
-- ---------------------------------------------------------------------
CREATE TABLE tbl_usu (
    usu_id       INT AUTO_INCREMENT,
    usu_nom      VARCHAR(100)  NOT NULL,
    usu_ape      VARCHAR(100)  NOT NULL,
    usu_cor      VARCHAR(150)  NOT NULL,
    usu_pas      VARCHAR(255)  NOT NULL,
    usu_rol      VARCHAR(30)   NOT NULL DEFAULT 'Vendedor',
    usu_est      CHAR(1)       NOT NULL DEFAULT 'A',
    usu_fec_cre  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_usu_id  PRIMARY KEY (usu_id),
    CONSTRAINT uk_usu_cor UNIQUE (usu_cor),
    CONSTRAINT ck_usu_rol CHECK (usu_rol IN ('Administrador','Vendedor','Bodega')),
    CONSTRAINT ck_usu_est CHECK (usu_est IN ('A','I'))
);

-- ---------------------------------------------------------------------
-- Tabla 2: tbl_cli (Gestión de Clientes)
-- Clientes mayoristas y minoristas que compran productos.
-- ---------------------------------------------------------------------
CREATE TABLE tbl_cli (
    cli_id       INT AUTO_INCREMENT,
    cli_nom      VARCHAR(150)  NOT NULL,
    cli_tip      VARCHAR(10)   NOT NULL DEFAULT 'Minorista',
    cli_cor      VARCHAR(150)  NULL,
    cli_tel      VARCHAR(15)   NULL,
    cli_dir      VARCHAR(200)  NULL,
    cli_est      CHAR(1)       NOT NULL DEFAULT 'A',
    cli_fec_reg  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_cli_id  PRIMARY KEY (cli_id),
    CONSTRAINT uk_cli_cor UNIQUE (cli_cor),
    CONSTRAINT ck_cli_tip CHECK (cli_tip IN ('Mayorista','Minorista')),
    CONSTRAINT ck_cli_est CHECK (cli_est IN ('A','I'))
);

-- ---------------------------------------------------------------------
-- Tabla 3: tbl_pro (Gestión de Productos)
-- Catálogo de productos de consumo masivo con control de stock.
-- ---------------------------------------------------------------------
CREATE TABLE tbl_pro (
    pro_id   INT AUTO_INCREMENT,
    pro_nom  VARCHAR(150)   NOT NULL,
    pro_des  VARCHAR(300)   NULL,
    pro_cat  VARCHAR(50)    NULL,
    pro_pre  DECIMAL(10,2)  NOT NULL,
    pro_stk  INT            NOT NULL DEFAULT 0,
    pro_est  CHAR(1)        NOT NULL DEFAULT 'A',
    CONSTRAINT pk_pro_id  PRIMARY KEY (pro_id),
    CONSTRAINT ck_pro_pre CHECK (pro_pre >= 0),
    CONSTRAINT ck_pro_stk CHECK (pro_stk >= 0),
    CONSTRAINT ck_pro_est CHECK (pro_est IN ('A','I'))
);

-- ---------------------------------------------------------------------
-- Tabla 4: tbl_ven (Registro de Ventas - cabecera)
-- Enlaza cliente y usuario vendedor con el total transaccional.
-- ---------------------------------------------------------------------
CREATE TABLE tbl_ven (
    ven_id      INT AUTO_INCREMENT,
    ven_cli_id  INT            NOT NULL,
    ven_usu_id  INT            NOT NULL,
    ven_fec     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ven_tot     DECIMAL(10,2)  NOT NULL DEFAULT 0,
    ven_est     CHAR(1)        NOT NULL DEFAULT 'A',
    CONSTRAINT pk_ven_id     PRIMARY KEY (ven_id),
    CONSTRAINT fk_ven_cli_id FOREIGN KEY (ven_cli_id) REFERENCES tbl_cli (cli_id),
    CONSTRAINT fk_ven_usu_id FOREIGN KEY (ven_usu_id) REFERENCES tbl_usu (usu_id),
    CONSTRAINT ck_ven_tot    CHECK (ven_tot >= 0),
    CONSTRAINT ck_ven_est    CHECK (ven_est IN ('A','I'))
);

CREATE INDEX idx_ven_cli_id ON tbl_ven (ven_cli_id);
CREATE INDEX idx_ven_usu_id ON tbl_ven (ven_usu_id);

-- ---------------------------------------------------------------------
-- Tabla 5: tbl_dve (Detalle de Ventas)
-- Detalle de productos vendidos en cada transacción (relación N:M
-- resuelta entre tbl_ven y tbl_pro).
-- ---------------------------------------------------------------------
CREATE TABLE tbl_dve (
    dve_id       INT AUTO_INCREMENT,
    dve_ven_id   INT            NOT NULL,
    dve_pro_id   INT            NOT NULL,
    dve_can      INT            NOT NULL,
    dve_pre_uni  DECIMAL(10,2)  NOT NULL,
    dve_sub      DECIMAL(10,2)  NOT NULL,
    CONSTRAINT pk_dve_id     PRIMARY KEY (dve_id),
    CONSTRAINT fk_dve_ven_id FOREIGN KEY (dve_ven_id) REFERENCES tbl_ven (ven_id),
    CONSTRAINT fk_dve_pro_id FOREIGN KEY (dve_pro_id) REFERENCES tbl_pro (pro_id),
    CONSTRAINT ck_dve_can    CHECK (dve_can > 0),
    CONSTRAINT ck_dve_preuni CHECK (dve_pre_uni >= 0),
    CONSTRAINT ck_dve_sub    CHECK (dve_sub >= 0)
);

CREATE INDEX idx_dve_ven_id ON tbl_dve (dve_ven_id);
CREATE INDEX idx_dve_pro_id ON tbl_dve (dve_pro_id);

-- =====================================================================
-- Notas de convención:
-- * cli_tip: 'Mayorista' o 'Minorista'
-- * *_est:   'A' Activo, 'I' Inactivo (eliminación lógica, no física)
-- =====================================================================