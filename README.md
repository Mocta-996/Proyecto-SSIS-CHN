# EXAMEN TÉCNICO - INGENIERO DE DATOS

## Diseño de Modelos Conceptuales y Entidad Relacion

## 1. Modelos principales
### MODELO ENTIDAD RELACION

Analisis de diseño
#### CLIENTES (Personas Individuales y Jurídicas)

- Personas Individuales
- Personas Jurídicas

#### PRODUCTOS FINANCIEROS

- Cuentas Monetarias
- Préstamos
- Remesas

#### TRANSACCIONES 

- Registro completo de movimientos por producto
- Clasificación por tipo, canal y monto

#### EVALUACIONES DE RIESGO

Cumplimiento normativas SIB (categorías A, B, C, D, E)

- Categoría A: Riesgo normal
- Categoría B: Riesgo superior al normal
- Categoría C: Con expectativa de pérdidas
- Categoría D: Con expectativa de pérdidas significativas
- Categoría E: Riesgo de irrecuperabilidad

#### AGENCIAS
- Información geográfica completa por departamento/municipio

#### Modelo ER
<img src='./modelos/ER-chn.png' />

### MODELO Data Mart
#### Modelo Implementado: **Modelo Constelación**
#### Dimensiones:
- Producto
- Agencia
- Cliente
#### Hechos:
- Contratos
- Evaluaciones de riesgos
- Transacciones

<img src='./modelos/DM-chn.png' />


## 2. Scripts DDL
Scripts DDL de las tablas principales del modelo ER y DataMart se encuentra en la carpeta raiz de este repositorio  ***ddl***

### 3. Creación de ETL en SSIS
Herramientas:
- SQL sever version 2022
- Visual studio version 2022

### Flujo de control 
El paquete desarrollado en SQL Server Integration Services (SSIS) implementa el proceso ETL (Extracción, Transformación y Carga) para poblar el datamart.

<img src='./modelos/Flujo de control.png' />

1. Limpieza de Tablas de Dimensiones

- El proceso inicia con la eliminación de datos existentes en las tablas de dimensiones del datamart y tablas de hechos.
Este paso garantiza que no existan registros duplicados o inconsistencias previas a la nueva carga.

2. Carga de Dimensiones
- Carga de dm_dim_producto

<img src='./modelos/dim_producto.png' />

- Carga de dm_dim_agencia

<img src='./modelos/dim_agencia.png' />

- Carga de dm_dim_cliente

<img src='./modelos/dim_cliente.png' />

3. Carga de Tablas de Hechos
- Carga de dm_fact_contrato

<img src='./modelos/fact_contrato.png' />

- Carga de dm_fact_transaccion

<img src='./modelos/fact_transaccion.png' />

- Carga de dm_fact_evaluacion_riesgo

<img src='./modelos/fact_evaluacion_riesgo.png' />

4. Orden de Ejecución

- El flujo de control está diseñado de forma secuencial:

5. Resultado Final

- Al finalizar la ejecución, el datamart chn_dw queda poblado con datos dummy, integrados y desnormalizados, listos para ser utilizados en consultas analíticas.

### 4. Consultas de Validación 
Escribe 3 consultas SQL que demuestren el uso correcto de tu modelo:

- Listar todos los clientes con productos en mora. 
```sql
SELECT 
    c.cliente_key,
    c.cliente_id,
    c.tipo_persona,
    c.primer_nombre,
    c.primer_apellido,
    c.segundo_apellido,
    c.dpi,
    c.nit,
    c.telefono,
    c.email,
    co.numero_contrato,
    co.estado AS estado_contrato,
    p.codigo_producto,
    p.nombre_producto,
    p.categoria AS categoria_producto,
    ag.nombre_agencia,
    ag.departamento,
    ag.municipio,
    co.monto_original,
    co.saldo_actual,
    co.saldo_actual,
    co.tasa_interes,
    co.moneda,
    co.fecha_apertura,
    co.fecha_vencimiento
FROM dm.dm_fact_contrato co
INNER JOIN dm.dm_dim_cliente c ON co.cliente_key = c.cliente_key
INNER JOIN dm.dm_dim_producto p ON co.producto_key = p.producto_key
INNER JOIN dm.dm_dim_agencia ag ON co.agencia_key = ag.agencia_key

WHERE co.estado = 'Activo'  
  AND co.fecha_vencimiento IS NOT NULL 
  AND co.fecha_vencimiento < GETDATE() 
  AND co.saldo_actual > 0  

ORDER BY 
    DATEDIFF(DAY, co.fecha_vencimiento, GETDATE()) DESC, 
    co.saldo_actual DESC; 
```
- Calcular el saldo total por tipo de cliente (individual vs jurídico).
```sql
SELECT 
    'COMPARATIVA INDIVIDUAL VS JURÍDICO' AS titulo_reporte,
    -- Tipo Individual
    SUM(CASE WHEN c.tipo_persona = 'I' THEN co.saldo_actual ELSE 0 END) AS saldo_total_individual,    
    -- Tipo Jurídico
    SUM(CASE WHEN c.tipo_persona = 'J' THEN co.saldo_actual ELSE 0 END) AS saldo_total_juridico

FROM dm.dm_fact_contrato co
INNER JOIN dm.dm_dim_cliente c ON co.cliente_key = c.cliente_key

WHERE co.estado = 'Activo'
  AND co.saldo_actual > 0;
```
