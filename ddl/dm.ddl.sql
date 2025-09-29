USE chn_dw;
GO
-- CREACION DE ESQUEMA PARA DATA MART
CREATE SCHEMA dm; 
GO


-- Dimensión Producto
CREATE TABLE dm.dm_dim_producto (
    producto_key INT IDENTITY(1,1),
    producto_id INT  NOT NULL, -- referencia al dbr_producto
    codigo_producto VARCHAR(20) NOT NULL,
    nombre_producto VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    CONSTRAINT PK_dm_dim_producto PRIMARY KEY (producto_key)
);

-- Dimensión Agencia
CREATE TABLE dm.dm_dim_agencia (
    agencia_key INT IDENTITY(1,1) NOT NULL,
    agencia_id INT, -- referencia al dbr_agencia
    codigo_agencia CHAR(10) NOT NULL,
    nombre_agencia VARCHAR(100) NOT NULL,
    direccion VARCHAR(200)  NOT NULL,
    departamento VARCHAR(50) NOT NULL,
    municipio VARCHAR(50) NOT NULL,
    CONSTRAINT PK_dm_dim_agencia PRIMARY KEY (agencia_key)
);

-- Dimensión Cliente
CREATE TABLE dm.dm_dim_cliente (
    cliente_key INT IDENTITY(1,1),
    cliente_id INT  NOT NULL, -- referencia al dbr_cliente
    tipo_persona CHAR(1) NOT NULL,
    tipo_persona_desc VARCHAR(50) NOT NULL,
    primer_nombre VARCHAR(50),
    segundo_nombre VARCHAR(50),
    primer_apellido VARCHAR(50),
    segundo_apellido VARCHAR(50),
    dpi VARCHAR(15),
    fecha_nacimiento DATE,
    genero CHAR(1),	
    estado_civil CHAR(1),	
    nacionalidad   VARCHAR(50) NOT NULL,
    razon_social VARCHAR(200) ,	
    nombre_comercial VARCHAR(200),	
    fecha_constitucion DATE ,	
    nit VARCHAR(15) NOT NULL,
    telefono VARCHAR(20) NOT NULL,	
    email VARCHAR(100) NOT NULL,	
    direccion VARCHAR(200) NOT NULL,	
    departamento VARCHAR(50) NOT NULL, 
    municipio VARCHAR(50) NOT NULL,
    ingresos_declarados DECIMAL(18,2),
    CONSTRAINT PK_dm_dim_cliente PRIMARY KEY (cliente_key)
);



--  TABLA DE HECHOS CONTRATOS
CREATE TABLE dm.dm_fact_contrato (
    contrato_key BIGINT IDENTITY(1,1) NOT NULL,
    contrato_id INT NOT NULL, -- referencia a dbr_contrato
    cliente_key INT NOT NULL,
    producto_key INT NOT NULL,
    agencia_key INT NOT NULL,
    fecha_apertura DATE NOT NULL,
    fecha_vencimiento DATE,	
    numero_contrato VARCHAR(30) NOT NULL,
    monto_original DECIMAL(18,2) NOT NULL,
    saldo_actual DECIMAL(18,2) NOT NULL,
    tasa_interes DECIMAL(8,4),
    plazo_meses INT,
    moneda CHAR(3) NOT NULL DEFAULT 'GTQ',
    estado VARCHAR(20) NOT NULL,
    CONSTRAINT PK_dm_fact_contrato PRIMARY KEY (contrato_key),
    CONSTRAINT FK_dm_fact_contrato_cliente FOREIGN KEY (cliente_key) REFERENCES dm.dm_dim_cliente(cliente_key),
    CONSTRAINT FK_dm_fact_contrato_producto FOREIGN KEY (producto_key) REFERENCES dm.dm_dim_producto(producto_key),
    CONSTRAINT FK_dm_fact_contrato_agencia FOREIGN KEY (agencia_key) REFERENCES dm.dm_dim_agencia(agencia_key),
    CONSTRAINT UK_dm_fact_contrato UNIQUE (numero_contrato)
);


-- TABLA DE HECHOS TRANSACCIONES
CREATE TABLE dm.dm_fact_transaccion (
    transaccion_key BIGINT IDENTITY(1,1) NOT NULL,
    transaccion_id BIGINT NOT NULL, -- referencia a dbr_transaccion
    contrato_key BIGINT NOT NULL,
    agencia_key INT NOT NULL,
    fecha_transaccion DATETIME2 NOT NULL,
    numero_transaccion VARCHAR(30) NOT NULL,
    codigo_tipo_transaccion VARCHAR(10) NOT NULL,
    es_debito BIT NOT NULL,	
    codigo_canal_transaccion VARCHAR(10) NOT NULL,
    monto DECIMAL(18,2) NOT NULL,
    moneda CHAR(3) NOT NULL DEFAULT 'GTQ',
    saldo_anterior DECIMAL(18,2),
    saldo_nuevo DECIMAL(18,2),
    descripcion VARCHAR(200),
    CONSTRAINT PK_dm_fact_transaccion PRIMARY KEY (transaccion_key),
    CONSTRAINT FK_dm_fact_transaccion_contrato FOREIGN KEY (contrato_key) REFERENCES dm.dm_fact_contrato(contrato_key),
    CONSTRAINT FK_dm_fact_transaccion_agencia FOREIGN KEY (agencia_key) REFERENCES dm.dm_dim_agencia(agencia_key),
    CONSTRAINT UK_dm_fact_transaccion_numero UNIQUE (numero_transaccion)
);


-- TABLA DE HECHOS EVALUACIONES DE RIESGO
CREATE TABLE dm.dm_fact_evaluacion_riesgo (
    evaluacion_key BIGINT IDENTITY(1,1) NOT NULL,
    evaluacion_id BIGINT NOT NULL, -- referencia a dbr_evaluacion_riesgo
    cliente_key INT NOT NULL,
    contrato_key BIGINT,
    fecha_evaluacion DATE,
    categoria_anterior CHAR(1),
    categoria_actual CHAR(1) NOT NULL,
    fecha_creacion DATETIME2,
    fecha_actualizacion DATETIME2,
    CONSTRAINT PK_dm_fact_evaluacion_riesgo PRIMARY KEY (evaluacion_key),
    CONSTRAINT FK_dm_fact_evaluacion_cliente FOREIGN KEY (cliente_key)  REFERENCES dm.dm_dim_cliente(cliente_key),
    CONSTRAINT FK_dm_fact_evaluacion_contrato FOREIGN KEY (contrato_key) REFERENCES dm.dm_fact_contrato(contrato_key)
);




-- Índices DataMart (dm)
CREATE NONCLUSTERED INDEX IDX_dm_fact_contrato_cliente_producto 
ON dm.dm_fact_contrato (cliente_key, producto_key) INCLUDE (saldo_actual);

CREATE NONCLUSTERED INDEX IDX_dm_fact_transaccion_fecha_canal 
ON dm.dm_fact_transaccion (fecha_transaccion_key, codigo_canal_transaccion) INCLUDE (monto);

CREATE NONCLUSTERED INDEX IX_dm_fact_evaluacion_cliente_fecha 
ON dm.dm_fact_evaluacion_riesgo (cliente_key, fecha_evaluacion_key DESC) 
INCLUDE (categoria_actual);

-- Índices columnstore para análisis
CREATE NONCLUSTERED COLUMNSTORE INDEX IDX_dm_fact_transaccion_columnstore 
ON dm.dm_fact_transaccion (fecha_transaccion_key, contrato_key, monto, codigo_canal_transaccion);