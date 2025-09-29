-- CREACION DE BASE DE DATOS
CREATE DATABASE chn_dw;
GO

USE chn_dw;
GO

-- CREACION DE ESQUEMA ENTIDAD RELACION 
CREATE SCHEMA dbr; 
GO

-- *************************************************************
-- ********************* MODELO RELACIONAL *********************
-- *************************************************************



-- TABLA TIPO PERSONA:
CREATE TABLE dbr.dbr_tipo_persona(
    tipo_persona_id INT IDENTITY(1,1) NOT NULL,
    codigo_tipo CHAR(1) NOT NULL, 
    descripcion VARCHAR(50) NOT NULL,
    CONSTRAINT PK_dbr_tipo_persona PRIMARY KEY (tipo_persona_id),
    CONSTRAINT UK_dbr_tipo_persona_codigo UNIQUE (codigo_tipo)	
);

INSERT INTO dbr.dbr_tipo_persona (codigo_tipo, descripcion) VALUES
('I', 'Persona Individual'),
('J', 'Persona Jurídica');


CREATE TABLE dbr.dbr_pais(
    pais_id INT IDENTITY(1,1) NOT NULL,
    codigo_pais  CHAR(3) NOT NULL,
    nombre VARCHAR(50) NOT NULL,	
    CONSTRAINT PK_dbr_pais PRIMARY KEY (pais_id),
    CONSTRAINT UK_dbr_pais_codigo UNIQUE (codigo_pais)
);

INSERT INTO dbr.dbr_pais (codigo_pais, nombre) VALUES
('GTM', 'Guatemala'),
('BLZ', 'Belice'),
('SLV', 'El Salvador'),
('HND', 'Honduras'),
('NIC', 'Nicaragua'),
('CRI', 'Costa Rica'),
('PAN', 'Panamá');

CREATE TABLE dbr.dbr_departamento(	
    departamento_id INT IDENTITY(1,1) NOT NULL,
    pais_id INT NOT NULL,
    codigo_departamento CHAR(2) NOT NULL,
    nombre_departamento VARCHAR(50) NOT NULL,	
    CONSTRAINT PK_dbr_departamento PRIMARY KEY (departamento_id),
    CONSTRAINT FK_dbr_departamento_pais FOREIGN KEY (pais_id) REFERENCES dbr.dbr_pais(pais_id),
    CONSTRAINT UK_dbr_departamento_codigo UNIQUE (codigo_departamento)
);

INSERT INTO dbr.dbr_departamento (pais_id, codigo_departamento, nombre_departamento)
SELECT 
    (SELECT pais_id FROM dbr.dbr_pais WHERE codigo_pais = 'GTM'),
    codigo,
    nombre
FROM (
    VALUES
    ('01', 'Guatemala'),
    ('02', 'El Progreso'),
    ('03', 'Sacatepéquez'),
    ('04', 'Chimaltenango'),
    ('05', 'Escuintla'),
    ('06', 'Santa Rosa'),
    ('07', 'Sololá'),
    ('08', 'Totonicapán'),
    ('09', 'Quetzaltenango'),
    ('10', 'Suchitepéquez'),
    ('11', 'Retalhuleu'),
    ('12', 'San Marcos'),
    ('13', 'Huehuetenango'),
    ('14', 'Quiché'),
    ('15', 'Baja Verapaz'),
    ('16', 'Alta Verapaz'),
    ('17', 'Petén'),
    ('18', 'Izabal'),
    ('19', 'Zacapa'),
    ('20', 'Chiquimula'),
    ('21', 'Jalapa'),
    ('22', 'Jutiapa')
) AS Departamentos(codigo, nombre);

CREATE TABLE dbr.dbr_municipio(	
    municipio_id INT IDENTITY(1,1) NOT NULL,
    departamento_id INT NOT NULL,
    codigo_municipio CHAR(4) NOT NULL,
    nombre_municipio VARCHAR(50) NOT NULL,	
    CONSTRAINT PK_dbr_municipio PRIMARY KEY (municipio_id),
    CONSTRAINT FK_dbr_municipio_departamento FOREIGN KEY (departamento_id) REFERENCES dbr.dbr_departamento(departamento_id),
    CONSTRAINT UK_dbr_municipio_codigo UNIQUE (codigo_municipio)
);	
	
INSERT INTO dbr.dbr_municipio (departamento_id, codigo_municipio, nombre_municipio)
SELECT
    (SELECT departamento_id FROM dbr.dbr_departamento WHERE codigo_departamento = '01'),
    codigo_municipio,
    nombre_municipio
FROM (
    VALUES
    ('0101', 'Guatemala'),
    ('0102', 'Santa Catarina Pinula'),
    ('0103', 'San José Pinula'),
    ('0104', 'San José del Golfo'),
    ('0105', 'Palencia'),
    ('0106', 'Chinautla'),
    ('0107', 'San Pedro Ayampuc'),
    ('0108', 'Mixco'),
    ('0109', 'San Pedro Sacatepéquez'),
    ('0110', 'San Juan Sacatepéquez'),
    ('0111', 'San Raymundo'),
    ('0112', 'Chuarrancho'),
    ('0113', 'Fraijanes'),
    ('0114', 'Amatitlán'),
    ('0115', 'Villa Nueva'),
    ('0116', 'Villa Canales'),
    ('0117', 'San Miguel Petapa')
) AS Municipios(codigo_municipio, nombre_municipio);


CREATE TABLE dbr.dbr_categoria_producto(
    categoria_id INT IDENTITY(1,1) NOT NULL,
    codigo_categoria VARCHAR(10) NOT NULL,
    nombre_categoria VARCHAR(50) NOT NULL,	
    descripcion VARCHAR(200)	
    CONSTRAINT PK_dbr_categoria_producto PRIMARY KEY (categoria_id),
    CONSTRAINT UK_dbr_categoria_producto_codigo UNIQUE (codigo_categoria)
);

INSERT INTO dbr.dbr_categoria_producto (codigo_categoria, nombre_categoria, descripcion) VALUES
('CTA', 'Cuentas Monetarias', 'Productos de depósito para manejo de transacciones diarias.'),
('PRE', 'Préstamos', 'Productos de financiamiento para personas individuales o jurídicas.'),
('REM', 'Remesas', 'Servicios de recepción y envío de dinero.');


CREATE TABLE dbr.dbr_producto(	
    producto_id INT IDENTITY(1,1) NOT NULL,
    categoria_id INT NOT NULL,
    codigo_producto VARCHAR(20) NOT NULL,
    nombre_producto VARCHAR(100) NOT NULL,	
    CONSTRAINT PK_dbr_producto PRIMARY KEY (producto_id),
    CONSTRAINT FK_dbr_producto_categoria FOREIGN KEY (categoria_id) REFERENCES dbr.dbr_categoria_producto(categoria_id),
    CONSTRAINT UK_dbr_producto_codigo UNIQUE (codigo_producto)
);

INSERT INTO dbr.dbr_producto (categoria_id, codigo_producto, nombre_producto)
SELECT
    (SELECT categoria_id FROM dbr.dbr_categoria_producto WHERE codigo_categoria = 'CTA'),
    'CTA001',
    'Cuenta de Ahorro Clásico'
UNION ALL
SELECT
    (SELECT categoria_id FROM dbr.dbr_categoria_producto WHERE codigo_categoria = 'PRE'),
    'PRE001',
    'Préstamo Personal Rápido'
UNION ALL
SELECT
    (SELECT categoria_id FROM dbr.dbr_categoria_producto WHERE codigo_categoria = 'PRE'),
    'PRE002',
    'Crédito Hipotecario Vivienda'
UNION ALL
SELECT
    (SELECT categoria_id FROM dbr.dbr_categoria_producto WHERE codigo_categoria = 'REM'),
    'REM001',
    'Remesas familiares Express';


CREATE TABLE dbr.dbr_tipo_transaccion(
    tipo_transaccion_id INT IDENTITY(1,1) NOT NULL,
    codigo_tipo VARCHAR(10) NOT NULL,
    nombre_tipo VARCHAR(50) NOT NULL,	
    es_debito BIT NOT NULL,	
    CONSTRAINT PK_dbr_tipo_transaccion PRIMARY KEY (tipo_transaccion_id),
    CONSTRAINT UK_dbr_tipo_transaccion_codigo UNIQUE (codigo_tipo)
);

INSERT INTO dbr.dbr_tipo_transaccion (codigo_tipo, nombre_tipo, es_debito) VALUES
    ('DEP', 'Depósito', 0),
    ('RET', 'Retiro', 1),
    ('PAG', 'Pago', 1),
    ('DES', 'Desembolso', 0),
    ('TRA', 'Transferencia', 1);

CREATE TABLE dbr.dbr_canal_transaccion(
    canal_id INT IDENTITY(1,1) NOT NULL,
    codigo_canal VARCHAR(10) NOT NULL,
    nombre_canal VARCHAR(30) NOT NULL,	
    descripcion VARCHAR(100),	
    CONSTRAINT PK_canal_transaccion PRIMARY KEY (canal_id),
    CONSTRAINT UK_canal_transaccion_codigo UNIQUE (codigo_canal)
);
INSERT INTO dbr.dbr_canal_transaccion (codigo_canal, nombre_canal, descripcion) VALUES 
    ('VEN', 'Ventanilla', 'Atención en sucursal'),
    ('ATM', 'ATM', 'Cajero automático'),
    ('INT', 'Internet', 'Banca en línea'),
    ('MOB', 'Mobile', 'Aplicación móvil'),
    ('CHE', 'Cheque', 'Pago con cheque');

CREATE TABLE dbr.dbr_categoria_riesgo(	
    categoria_id INT IDENTITY(1,1) NOT NULL,
    codigo_categoria CHAR(1) NOT NULL,
    nombre_categoria VARCHAR(50) NOT NULL,
    CONSTRAINT PK_dbr_categoria_riesgo PRIMARY KEY (categoria_id),
    CONSTRAINT UK_dbr_categoria_riesgo_codigo UNIQUE (codigo_categoria)
);
INSERT INTO dbr.dbr_categoria_riesgo (codigo_categoria, nombre_categoria) VALUES
    ('A', 'Riesgo normal'),
    ('B', 'Riesgo superior al normal'),
    ('C', 'Con expectativa de recuperación'),
    ('D', 'Con expectativa de recuperación limitada'),
    ('E', 'Riesgo de irrecuperabilidad');

CREATE TABLE dbr.dbr_agencia(
    agencia_id INT IDENTITY(1,1) NOT NULL,
    codigo_agencia CHAR(10) NOT NULL,
    nombre_agencia VARCHAR(100) NOT NULL,	
    municipio_id INT NOT NULL,
    direccion VARCHAR(200),	
    CONSTRAINT PK_dbr_agencia PRIMARY KEY (agencia_id),
    CONSTRAINT FK_dbr_agencia_municipio FOREIGN KEY (municipio_id) REFERENCES dbr.dbr_municipio(municipio_id),
    CONSTRAINT UK_dbr_agencia_codigo UNIQUE (codigo_agencia)
);

INSERT INTO dbr.dbr_agencia (codigo_agencia, nombre_agencia, municipio_id, direccion)
SELECT
    m.codigo_agencia,
    m.nombre_agencia,
    (SELECT municipio_id FROM dbr.dbr_municipio WHERE codigo_municipio = m.codigo_municipio),
    m.direccion
FROM (
    VALUES
    ('AG001', 'Agencia Roosevelt', '0101', 'Calzada Roosevelt 18-05 Zona 11'),
    ('AG004', 'Agencia Mixco Norte', '0108', 'Kilómetro 18.5 Calzada San Juan, C.C.'),
    ('AG005', 'Agencia Villa Nueva Sur', '0115', '2da. Avenida 6-25 Zona 4, C.C. Metrocentro'),
    ('AG006', 'Agencia San Miguel Petapa', '0117', 'Avenida Principal 3-10 Zona 1, Plaza Petapa'),
    ('AG007', 'Agencia Santa Catarina', '0102', 'Diagonal 6 10-01 Zona 0, C.C. Pradera'),
    ('AG008', 'Agencia Amatitlán', '0114', '6a Calle 4-00 Zona 2, cerca del lago'),
    ('AG009', 'Agencia Fraijanes', '0113', 'Km 20 Carretera a El Salvador, C.C.'),
    ('AG010', 'Agencia San Juan', '0110', '4a Calle 8-15 Zona 3, C.C. San Juan'),
    ('AG011', 'Agencia San Raymundo', '0111', 'Calle del Cementerio 1-50, Zona 1'),
    ('AG012', 'Agencia Villa Canales', '0116', 'Av. Principal 1-05 Zona 3, C.C.'),
    ('AG013', 'Agencia San José Pinula', '0103', '3ra. Calle 9-80 Zona 1, El Centro'),
    ('AG014', 'Agencia Palencia', '0105', 'Aldea Agua Zarca, Frente a la Municipalidad'),
    ('AG015', 'Agencia San Pedro Ayampuc', '0107', 'Calle Central 5-50, Zona 1'),
    ('AG016', 'Agencia San Pedro Sacatepéquez', '0109', '8va. Avenida 2-30, C.C. Sacatepéquez'),
    ('AG017', 'Agencia Chinautla', '0106', '5ta Calle 0-50 Zona 1, C.C.'),
    ('AG018', 'Agencia Chuarrancho', '0112', 'Avenida Central 3-10, Zona 1'),
    ('AG019', 'Agencia San José del Golfo', '0104', '4ta. Calle 2-25, Zona Central')
) AS m (codigo_agencia, nombre_agencia, codigo_municipio, direccion);

CREATE TABLE dbr.dbr_cliente(
    cliente_id INT IDENTITY(1,1) NOT NULL,
    tipo_persona_id INT NOT NULL,	
    primer_nombre VARCHAR(50),	
    segundo_nombre VARCHAR(50),	
    primer_apellido VARCHAR(50),	
    segundo_apellido VARCHAR(50),		
    dpi VARCHAR(15),
    fecha_nacimiento DATE,	
    genero CHAR(1),	
    estado_civil CHAR(1),	
    nacionalidad   INT NOT NULL,
    razon_social VARCHAR(200),	
    nombre_comercial VARCHAR(200),	
    fecha_constitucion DATE,	
    nit VARCHAR(15),
    telefono VARCHAR(20),	
    email VARCHAR(100),	
    direccion VARCHAR(200),	
    municipio_id INT NOT NULL,
    ingresos_declarados DECIMAL(18,2),	
    CONSTRAINT PK_dbr_cliente PRIMARY KEY (cliente_id),
    CONSTRAINT FK_dbr_cliente_tipo_persona FOREIGN KEY (tipo_persona_id) REFERENCES dbr.dbr_tipo_persona(tipo_persona_id),
    CONSTRAINT FK_dbr_cliente_municipio FOREIGN KEY (municipio_id) REFERENCES dbr.dbr_municipio(municipio_id),
    CONSTRAINT FK_dbr_cliente_nacionalidad FOREIGN KEY (nacionalidad) REFERENCES dbr.dbr_pais(pais_id),
    CONSTRAINT UK_dbr_cliente_nit UNIQUE (nit)
);

INSERT INTO dbr.dbr_cliente (
    tipo_persona_id, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, dpi, fecha_nacimiento, genero, estado_civil, nacionalidad,
    razon_social, nombre_comercial, fecha_constitucion, nit, telefono, email, direccion, municipio_id, ingresos_declarados
)
SELECT
    (SELECT tipo_persona_id FROM dbr.dbr_tipo_persona WHERE codigo_tipo = 'I'),
    m.primer_nombre, m.segundo_nombre, m.primer_apellido, m.segundo_apellido, m.dpi, m.fecha_nacimiento, m.genero, m.estado_civil,
    (SELECT pais_id FROM dbr.dbr_pais WHERE codigo_pais = 'GTM'),
    NULL, NULL, NULL, m.nit, m.telefono, m.email, m.direccion,
    (SELECT municipio_id FROM dbr.dbr_municipio WHERE codigo_municipio = m.codigo_municipio),
    m.ingresos_declarados
FROM (
    VALUES
    ('María', 'Alejandra', 'Pérez', 'López', '3050123450101', '1995-03-15', 'F', 'S', '305012345', '55112233', 'maria.perez@email.com', 'Avenida Petapa 1-10, Zona 12', '0101', 8500.00),
    ('Juan', 'Carlos', 'García', 'Reyes', '2800678900108', '1988-11-20', 'M', 'C', '280067890', '55443322', 'jcgarcia@email.com', '12 Calle 4-55, Colonia Linda Vista', '0108', 12500.50),
    ('Sofía', NULL, 'Hernández', 'Vargas', '1900112230115', '2001-07-28', 'F', 'S', '190011223', '44556677', 'sofia.h@email.com', 'Ruta El Naranjo Km 19', '0115', 5200.00),
    ('Pedro', 'Luis', 'Soto', 'Mejía', '2501334450102', '1975-01-10', 'M', 'D', '250133445', '33998877', 'pedro.soto@email.com', 'Boulevard Principal 22-01', '0102', 20000.75),
    ('Ana', 'Lucía', 'Castillo', 'Méndez', '3200556670114', '1990-09-01', 'F', 'U', '320055667', '77665544', 'ana.castillo@email.com', 'Calle Real 8-10, El Centro', '0114', 9800.00),
    ('Ricardo', NULL, 'Chávez', 'Alvarado', '2010887760104', '1982-04-05', 'M', 'C', '201088776', '88776655', 'ricardo.c@email.com', 'Zona 4, Centro Comercial', '0113', 15000.00),
    ('Elena', 'Beatriz', 'Morales', 'Ramos', '1805998870117', '1970-12-30', 'F', 'S', '180599887', '80599887', 'elena.m@email.com', 'Colonia Las Flores 5-20', '0117', 7300.25)
) AS m (primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, dpi, fecha_nacimiento, genero, estado_civil, nit, telefono, email, direccion, codigo_municipio, ingresos_declarados);

INSERT INTO dbr.dbr_cliente (
    tipo_persona_id, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido, dpi, fecha_nacimiento, genero, estado_civil, nacionalidad,
    razon_social, nombre_comercial, fecha_constitucion, nit, telefono, email, direccion, municipio_id, ingresos_declarados
)
SELECT
    (SELECT tipo_persona_id FROM dbr.dbr_tipo_persona WHERE codigo_tipo = 'J'),
    NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
    (SELECT pais_id FROM dbr.dbr_pais WHERE codigo_pais = 'GTM'),
    j.razon_social, j.nombre_comercial, j.fecha_constitucion, j.nit, j.telefono, j.email, j.direccion,
    (SELECT municipio_id FROM dbr.dbr_municipio WHERE codigo_municipio = j.codigo_municipio),
    j.ingresos_declarados
FROM (
    VALUES
    ('Inversiones Globales, S.A.', 'INVGLOBAL', '2015-05-20', '123450101', '22334455', 'contabilidad@invglobal.com', 'Avenida Reforma 10-00, Edificio', '0101', 500000.00),
    ('Tecno Soluciones Ltda.', 'TecnoSol', '2018-09-10', '678900108', '22446688', 'ventas@tecnosol.gt', 'Zona Franca 3-10, Bodega #5', '0108', 350000.00),
    ('Comercializadora del Sur', 'SURCOM', '2020-02-01', '887760104', '22557799', 'gerencia@surcom.net', 'Kilómetro 15.5 Carretera al Pacífico', '0115', 750000.00)
) AS j (razon_social, nombre_comercial, fecha_constitucion, nit, telefono, email, direccion, codigo_municipio, ingresos_declarados);

CREATE TABLE dbr.dbr_contrato_cliente(
    contrato_id INT IDENTITY(1,1) NOT NULL,	
    numero_contrato VARCHAR(30) NOT NULL,
    cliente_id INT NOT NULL,
    producto_id INT NOT NULL,
    agencia_id INT NOT NULL,
    fecha_apertura DATE NOT NULL,	
    monto_original DECIMAL(18,2) NOT NULL,	
    saldo_actual DECIMAL(18,2) NOT NULL,	
    tasa_interes DECIMAL(8,4),	
    plazo_meses INT,	
    fecha_vencimiento DATE,	
    estado VARCHAR(20) NOT NULL DEFAULT 'Activo',	
    moneda CHAR(3) NOT NULL DEFAULT 'GTQ',	
    CONSTRAINT PK_dbr_contrato_cliente PRIMARY KEY (contrato_id),
    CONSTRAINT FK_dbr_contrato_cliente FOREIGN KEY (cliente_id) REFERENCES dbr.dbr_cliente(cliente_id),
    CONSTRAINT FK_dbr_contrato_producto FOREIGN KEY (producto_id) REFERENCES dbr.dbr_producto(producto_id),
    CONSTRAINT FK_dbr_contrato_agencia FOREIGN KEY (agencia_id) REFERENCES dbr.dbr_agencia(agencia_id),
    CONSTRAINT UK_dbr_contrato_numero UNIQUE (numero_contrato)
);	

INSERT INTO dbr.dbr_contrato_cliente (
    numero_contrato, cliente_id, producto_id, agencia_id, fecha_apertura, 
    monto_original, saldo_actual, tasa_interes, plazo_meses, fecha_vencimiento, estado, moneda
)
SELECT
    c.numero_contrato,
    (SELECT cliente_id FROM dbr.dbr_cliente WHERE nit = c.cliente_nit),
    (SELECT producto_id FROM dbr.dbr_producto WHERE codigo_producto = c.codigo_producto),
    (SELECT agencia_id FROM dbr.dbr_agencia WHERE codigo_agencia = c.codigo_agencia),
    c.fecha_apertura, c.monto_original, c.saldo_actual, c.tasa_interes, c.plazo_meses, 
    c.fecha_vencimiento, c.estado, c.moneda
FROM (
    VALUES
    ('PRE-JCG-001', '305012345', 'PRE001', 'AG004', '2023-10-01', 50000.00, 48500.00, 0.1250, 48, '2027-10-01', 'Activo', 'GTQ'),
    ('PRE-PLS-002', '280067890', 'PRE001', 'AG007', '2024-05-10', 150000.00, 145000.00, 0.0800, 60, '2029-05-10', 'Activo', 'GTQ'),
    ('PRE-INV-003', '123450101', 'PRE002', 'AG012', '2022-01-20', 1000000.00, 850000.00, 0.0750, 180, '2037-01-20', 'Activo', 'USD'), 
    ('PRE-EMR-004', '190011223', 'PRE001', 'AG006', '2024-01-15', 30000.00, 30000.00, 0.1300, 36, '2027-01-15', 'Mora', 'GTQ'),
    ('PRE-SUR-005', '678900108', 'REM001', 'AG005', '2023-03-01', 250000.00, 250000.00, 0.0950, NULL, NULL, 'Activo', 'GTQ'),
    ('CTA-MAL-001', '250133445', 'CTA001', 'AG001', '2021-08-25', 0.00, 15300.75, 0.0100, NULL, NULL, 'Activo', 'GTQ'),
    ('CTA-SHV-002', '320055667', 'CTA001', 'AG005', '2024-04-10', 0.00, 3200.50, 0.0100, NULL, NULL, 'Activo', 'GTQ'),
    ('CTA-RCA-003', '201088776', 'CTA001', 'AG009', '2024-09-01', 10000.00, 10000.00, 0.0550, 12, '2025-09-01', 'Activo', 'GTQ'),
    ('CTA-TSL-004', '123450101', 'CTA001', 'AG015', '2020-11-01', 0.00, 85000.90, 0.0000, NULL, NULL, 'Activo', 'GTQ'),
    ('CTA-ALC-005', '180599887', 'CTA001', 'AG008', '2023-05-15', 0.00, 7500.15, 0.0100, NULL, NULL, 'Cerrado', 'GTQ')
) AS c (numero_contrato, cliente_nit, codigo_producto, codigo_agencia, fecha_apertura, monto_original, saldo_actual, tasa_interes, plazo_meses, fecha_vencimiento, estado, moneda);

CREATE TABLE dbr.dbr_transaccion(
    transaccion_id BIGINT IDENTITY(1,1) NOT NULL,
    numero_transaccion VARCHAR(30) NOT NULL,
    contrato_id INT NOT NULL,
    tipo_transaccion_id INT NOT NULL,
    canal_id INT NOT NULL,
    agencia_id INT NOT NULL,
    fecha_transaccion DATETIME2 NOT NULL,	
    monto DECIMAL(18,2) NOT NULL,	
    moneda CHAR(3) NOT NULL DEFAULT 'GTQ',	
    saldo_anterior DECIMAL(18,2),	
    saldo_nuevo DECIMAL(18,2),	
    descripcion VARCHAR(200),
    CONSTRAINT PK_dbr_transaccion PRIMARY KEY (transaccion_id),
    CONSTRAINT FK_dbr_transaccion_contrato FOREIGN KEY (contrato_id) REFERENCES dbr.dbr_contrato_cliente(contrato_id),
    CONSTRAINT FK_dbr_transaccion_tipo FOREIGN KEY (tipo_transaccion_id) REFERENCES dbr.dbr_tipo_transaccion(tipo_transaccion_id),
    CONSTRAINT FK_dbr_transaccion_canal FOREIGN KEY (canal_id) REFERENCES dbr.dbr_canal_transaccion(canal_id),
    CONSTRAINT FK_dbr_transaccion_agencia FOREIGN KEY (agencia_id) REFERENCES dbr.dbr_agencia(agencia_id),
    CONSTRAINT UK_dbr_transaccion_numero UNIQUE (numero_transaccion)
);

INSERT INTO dbr.dbr_transaccion (
    numero_transaccion, contrato_id, tipo_transaccion_id, canal_id, agencia_id, 
    fecha_transaccion, monto, moneda, saldo_anterior, saldo_nuevo, descripcion
)
SELECT
    t.numero_transaccion,
    (SELECT contrato_id FROM dbr.dbr_contrato_cliente WHERE numero_contrato = t.numero_contrato),
    (SELECT tipo_transaccion_id FROM dbr.dbr_tipo_transaccion WHERE codigo_tipo = t.codigo_tipo),
    (SELECT canal_id FROM dbr.dbr_canal_transaccion WHERE codigo_canal = t.codigo_canal),
    (SELECT agencia_id FROM dbr.dbr_agencia WHERE codigo_agencia = t.codigo_agencia),
    t.fecha_transaccion, t.monto, t.moneda, t.saldo_anterior, t.saldo_nuevo, t.descripcion
FROM (
    VALUES
    ('TRX0001', 'CTA-MAL-001', 'DEP', 'VEN', 'AG001', '2025-01-05 10:15:00', 5000.00, 'GTQ', 15300.75, 20300.75, 'Depósito en efectivo'),
    ('TRX0002', 'CTA-SHV-002', 'RET', 'ATM', 'AG005', '2025-01-05 15:30:00', 300.00, 'GTQ', 3200.50, 2900.50, 'Retiro en cajero automático'),
    ('TRX0003', 'PRE-JCG-001', 'PAG', 'INT', 'AG004', '2025-01-06 08:00:00', 1500.00, 'GTQ', 48500.00, 47000.00, 'Pago de cuota mensual por banca en línea'),
    ('TRX0004', 'CTA-RCA-003', 'TRA', 'MOB', 'AG007', '2025-01-06 11:45:00', 10000.00, 'GTQ', 85000.90, 75000.90, 'Transferencia a proveedor'),
    ('TRX0005', 'PRE-PLS-002', 'PAG', 'CHE', 'AG009', '2025-01-07 09:30:00', 5000.00, 'USD', 850000.00, 845000.00, 'Pago de amortización con cheque'),
    ('TRX0006', 'PRE-INV-003', 'DES', 'VEN', 'AG005', '2025-01-07 14:00:00', 50000.00, 'GTQ', 250000.00, 250000.00, 'Uso de línea de crédito (Desembolso)'),
    ('TRX0007', 'CTA-TSL-004', 'DEP', 'MOB', 'AG001', '2025-01-08 07:00:00', 1000.00, 'GTQ', 20300.75, 21300.75, 'Abono de nómina'),
    ('TRX0008', 'CTA-ALC-005', 'RET', 'VEN', 'AG005', '2025-01-08 12:00:00', 1500.00, 'GTQ', 2900.50, 1400.50, 'Retiro en ventanilla'),
    ('TRX0009', 'PRE-EMR-004', 'PAG', 'INT', 'AG006', '2025-01-09 18:30:00', 2000.00, 'GTQ', 30000.00, 28000.00, 'Pago parcial de cuota atrasada'),
    ('TRX0010', 'CTA-MAL-001', 'DEP', 'CHE', 'AG012', '2025-01-10 09:00:00', 5000.00, 'GTQ', 75000.90, 80000.90, 'Depósito de cheque')
) AS t (numero_transaccion, numero_contrato, codigo_tipo, codigo_canal, codigo_agencia, fecha_transaccion, monto, moneda, saldo_anterior, saldo_nuevo, descripcion);

CREATE TABLE dbr.dbr_evaluaciones_riesgo(
    evaluacion_id BIGINT IDENTITY(1,1) NOT NULL,
    cliente_id INT NOT NULL,
    contrato_id INT,
    categoria_anterior_id INT,
    categoria_actual_id INT NOT NULL,
    fecha_evaluacion DATE NOT NULL,	
    fecha_creacion DATETIME2 NOT NULL DEFAULT GETDATE(),	
    fecha_actualizacion DATETIME2 NOT NULL DEFAULT GETDATE(),	
    CONSTRAINT PK_dbr_evaluaciones_riesgo PRIMARY KEY (evaluacion_id),
    CONSTRAINT FK_dbr_evaluaciones_cliente FOREIGN KEY (cliente_id) REFERENCES dbr.dbr_cliente(cliente_id),
    CONSTRAINT FK_dbr_evaluaciones_contrato FOREIGN KEY (contrato_id) REFERENCES dbr.dbr_contrato_cliente(contrato_id),
    CONSTRAINT FK_dbr_evaluaciones_cat_anterior FOREIGN KEY (categoria_anterior_id) REFERENCES dbr.dbr_categoria_riesgo(categoria_id),
    CONSTRAINT FK_dbr_evaluaciones_cat_actual FOREIGN KEY (categoria_actual_id) REFERENCES dbr.dbr_categoria_riesgo(categoria_id)
);	

INSERT INTO dbr.dbr_evaluaciones_riesgo (
    cliente_id, contrato_id, categoria_anterior_id, categoria_actual_id, fecha_evaluacion
)
SELECT
    (SELECT cliente_id FROM dbr.dbr_contrato_cliente WHERE numero_contrato = e.numero_contrato) AS cliente_id,
    (SELECT contrato_id FROM dbr.dbr_contrato_cliente WHERE numero_contrato = e.numero_contrato) AS contrato_id,
    CASE WHEN e.codigo_anterior IS NOT NULL THEN (SELECT categoria_id FROM dbr.dbr_categoria_riesgo WHERE codigo_categoria = e.codigo_anterior) ELSE NULL END AS categoria_anterior_id,
    (SELECT categoria_id FROM dbr.dbr_categoria_riesgo WHERE codigo_categoria = e.codigo_actual) AS categoria_actual_id,
    
    e.fecha_evaluacion
FROM (
    VALUES
    ('PRE-JCG-001', NULL, 'A', '2023-10-01'), 
    ('PRE-PLS-002', 'A', 'B', '2024-08-15'), 
    ('PRE-INV-003', NULL, 'A', '2022-01-20'), 
    ('PRE-EMR-004', 'C', 'E', '2025-01-01'), 
    ('CTA-RCA-003', NULL, 'A', '2024-09-01'), 
    ('PRE-SUR-005', 'B', 'B', '2024-07-01') 

) AS e (numero_contrato, codigo_anterior, codigo_actual, fecha_evaluacion);

-- INDICES 

CREATE NONCLUSTERED INDEX IDX_dbr_contrato_cliente_estado 
ON dbr.dbr_contrato_cliente (cliente_id, estado) INCLUDE (saldo_actual);

CREATE NONCLUSTERED INDEX IDX_dbr_transaccion_fecha_monto 
ON dbr.dbr_transaccion (fecha_transaccion, monto DESC);



/*-- verificar indices guardados
EXECUTE sp_helpindex 'dbr.dbr_cliente';
EXECUTE sp_helpindex 'dbr.dbr_contrato_cliente';
EXECUTE sp_helpindex 'dbr.dbr_transaccion';
EXECUTE sp_helpindex 'dbr.dbr_evaluaciones_riesgo';
EXECUTE sp_helpindex 'dbr.dbr_agencia';

-- eliminar indices
DROP INDEX IDX_dbr_cliente_nit ON dbr.dbr_cliente;*/