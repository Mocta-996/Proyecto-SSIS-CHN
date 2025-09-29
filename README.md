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

<img src='./modelos/consulta1.png' />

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

<img src='./modelos/consulta2.png' />

- Mostrar el histórico de clasificaciones de riesgo de un cliente específico.
```sql
SELECT 
    er.evaluacion_key,
    er.fecha_evaluacion,
    c.tipo_persona,
    c.primer_nombre,
    c.primer_apellido,
    c.segundo_apellido,
    c.dpi,
    c.nit,
    er.categoria_anterior,
    er.categoria_actual
FROM dm.dm_fact_evaluacion_riesgo er
INNER JOIN dm.dm_dim_cliente c ON er.cliente_key = c.cliente_key
INNER JOIN dm.dm_fact_contrato co ON er.contrato_key = co.contrato_key
WHERE er.cliente_key = 138
AND (er.categoria_anterior IN ('C', 'D', 'E') OR er.categoria_actual IN ('C', 'D', 'E'))
ORDER BY er.fecha_evaluacion;
```

<img src='./modelos/consulta3.png' />


### 6. Detección de Anomalías
Crea una consulta para detectar posibles casos de lavado de dinero: clientes con
transacciones superiores al 300% de su promedio histórico en los últimos 30 días.

```sql
WITH promedio_historico AS (
  SELECT 
    ft.contrato_key,
    c.cliente_key,
    c.primer_nombre,
    c.primer_apellido, 
    c.razon_social,
    fc.fecha_apertura,
    AVG(ft.monto) AS promedio_historico_monto
  FROM dm.dm_fact_transaccion ft
  INNER JOIN dm.dm_fact_contrato fc ON ft.contrato_key = fc.contrato_key
  INNER JOIN dm.dm_dim_cliente c ON fc.cliente_key = c.cliente_key
  WHERE ft.fecha_transaccion < DATEADD(DAY, -30, GETDATE()) 
  GROUP BY ft.contrato_key, c.cliente_key,c.cliente_key,
    c.primer_nombre,
    c.primer_apellido, 
    c.razon_social,
    fc.fecha_apertura
),
transacciones_recientes AS (
    SELECT 
        ft.contrato_key,
        ft.fecha_transaccion,
        ft.numero_transaccion,
        ft.monto,
        ft.codigo_tipo_transaccion,
        ft.codigo_canal_transaccion,
        ft.descripcion
    FROM dm.dm_fact_transaccion ft
    WHERE ft.fecha_transaccion <  GETDATE() 
),
casos_sospechosos AS (
    SELECT 
        fc.cliente_key,
        c.primer_nombre + ' ' + c.primer_apellido + ' '+ c.razon_social AS nombre_cliente,
        ph.promedio_historico_monto,
        tr.fecha_transaccion,
        tr.numero_transaccion,
        tr.monto,
        tr.codigo_tipo_transaccion,
        tr.codigo_canal_transaccion,
        tr.descripcion,
        (tr.monto / ph.promedio_historico_monto) * 100 AS porcentaje_vs_promedio
    FROM transacciones_recientes tr
    INNER JOIN dm.dm_fact_contrato fc ON tr.contrato_key = fc.contrato_key
    INNER JOIN dm.dm_dim_cliente c ON fc.cliente_key = c.cliente_key
    INNER JOIN promedio_historico ph ON tr.contrato_key = ph.contrato_key
    WHERE tr.monto > (ph.promedio_historico_monto * 3) 
      AND ph.promedio_historico_monto > 0 
)
SELECT 
    cs.cliente_key,
    cs.nombre_cliente,
    FORMAT(cs.promedio_historico_monto, 'C', 'es-GT') AS promedio_historico,
    cs.fecha_transaccion,
    cs.numero_transaccion,
    FORMAT(cs.monto, 'C', 'es-GT') AS monto_transaccion,
    cs.codigo_tipo_transaccion,
    cs.codigo_canal_transaccion,
    cs.descripcion,
    CONCAT(FORMAT(cs.porcentaje_vs_promedio, 'N1'), '%') AS porcentaje_sobre_promedio
FROM casos_sospechosos cs
ORDER BY cs.porcentaje_vs_promedio DESC, cs.fecha_transaccion DESC;
```


### 7. Optimización de Query 
Optimiza esta consulta y sugiere índices:

```sql
SELECT c.nombre, p.tipo_producto, t.fecha, t.monto
FROM clientes c, productos p, transacciones t
WHERE c.cliente_id = p.cliente_id
 AND p.producto_id = t.producto_id
 AND t.fecha >= '2024-01-01'
 AND t.monto > 50000
ORDER BY t.fecha DESC;
```

- *Cambiar condicionales AND por JOINS explicitos, ya que las condicionales por cada tabla es una sintaxis antigua*

```sql
SELECT c.nombre, p.tipo_producto, t.fecha, t.monto
FROM transacciones t
  INNER JOIN productos p ON t.producto_id = p.producto_id
  INNER JOIN clientes c ON p.cliente_id = c.cliente_id
WHERE t.fecha >= '2024-01-01'
  AND t.monto > 50000
ORDER BY t.fecha DESC;
```

- Posibles indices

```sql
-- para la tabla de transacciones
CREATE NONCLUSTERED INDEX IDX_transacciones_fecha
ON transacciones (fecha DESC, monto);

CREATE NONCLUSTERED INDEX IDX_productos_tipo_producto
ON productos (tipo_producto);
```

### 8. Limpieza de Datos 
Diseña un proceso de limpieza para datos de
clientes guatemaltecos con problemas de formato en DPI, NIT, teléfonos y
direcciones.

Se propone el siguiente flujo para limpiar datos.

<img src='./modelos/limpieza/flujo.png' />


#### Elementos:
- **Tarea script:**

Elemento para cargar, analizar y limpiar datos DPI, NIT, teléfonos y
direcciones, a partir de la carga de datos de un origen (tabla) y guardar dichos datos limpios en una tabla temporal, mediante un script con el lenguaje C#. 

El proceso de limpieza consiste en analizar cada registro con una determinada expresion regular REGEX. 

**Script propuesto**
```cs
public void Main()
{
    // TODO: Add your code here

    //Dts.TaskResult = (int)ScriptResults.Success;
    try {
        // Variables del paquete
        string TablaOrigen = Dts.Variables["User::TablaOrigen"].Value.ToString();
        string TablaDestino = Dts.Variables["User::TablaDestino"].Value.ToString();
        string FolderError = Dts.Variables["User::FolderError"].Value.ToString();

        // Expresiones regularess
        Regex dpiRegex = new Regex(@"^\d{13}$");
        Regex nitRegex = new Regex(@"^\d{8}$");        
        Regex telefonoRegex = new Regex(@"^\d{8}$");   


        // Contadores para estadísticas
        int totalProcesados = 0;
        int totalValidos = 0;
        int totalRechazados = 0;

        // Conexión con SQL Server
        SqlConnection myADONETConnection = new SqlConnection();
        myADONETConnection = (SqlConnection)(Dts.Connections["PILOTUY.prueba"].AcquireConnection(Dts.Transaction) as SqlConnection);
        
        // Log de errores
        string errorLogFile = FolderError + $"LimpiezaErrorLog_{DateTime.Now:yyyyMMdd_HHmmss}.txt";
        StreamWriter errorLog = new StreamWriter(errorLogFile, true);

        // LEER DATOS DE LA TABLA ORIGEN
        string selectQuery = $@"SELECT cliente_id, dpi, nit, telefono, primer_nombre, primer_apellido, direccion, email, tipo_persona, fecha_nacimiento FROM {TablaOrigen}";  

        SqlCommand selectCommand = new SqlCommand(selectQuery, myADONETConnection);
        SqlDataReader reader = selectCommand.ExecuteReader();

        while (reader.Read())
        {
            totalProcesados++;
            
            // OBTENER DATOS DEL READER
            int clienteId = reader.IsDBNull("cliente_id") ? 0 : reader.GetInt32("cliente_id");
            string dpiOriginal = reader.IsDBNull("dpi") ? "" : reader.GetString("dpi").Trim();
            string nitOriginal = reader.IsDBNull("nit") ? "" : reader.GetString("nit").Trim();
            string telefonoOriginal = reader.IsDBNull("telefono") ? "" : reader.GetString("telefono").Trim();
            string direccion = reader.IsDBNull("direccion") ? "" : reader.GetString("direccion").Trim();

            // LIMPIAR Y VALIDAR DATOS
            string dpiLimpio = LimpiarDPI(dpiOriginal, dpiRegex);
            string nitLimpio = LimpiarNIT(nitOriginal, nitRegex);
            string telefonoLimpio = LimpiarTelefono(telefonoOriginal, telefonoRegex);
            string direccionLimpia = LimpiarDireccion(direccion);

            // Validar si el registro es válido
            bool esValido = !string.IsNullOrEmpty(dpiLimpio) && !string.IsNullOrEmpty(nitLimpio) && !string.IsNullOrEmpty(telefonoLimpio) && !string.IsNullOrEmpty(nombreCompleto);

            if (esValido)
            {
                totalValidos++;
                InsertarRegistroLimpio(clienteId, dpiLimpio, nitLimpio, telefonoLimpio,  direccionLimpia,TablaDestino);
            }
            else
            {
                totalRechazados++;
                // REGISTRAR ERROR
                errorLog.WriteLine($"Cliente ID {clienteId}: DATOS INVÁLIDOS");
                errorLog.WriteLine($"  DPI Original: '{dpiOriginal}' -> Limpio: '{dpiLimpio}'");
                errorLog.WriteLine($"  NIT Original: '{nitOriginal}' -> Limpio: '{nitLimpio}'");
                errorLog.WriteLine($"  Teléfono Original: '{telefonoOriginal}' -> Limpio: '{telefonoLimpio}'");
                errorLog.WriteLine("---");
            }
        }

        reader.Close();
        errorLog.Close();

        // Guardar estadísticas en variables para uso posterior
        Dts.Variables["User::TotalProcesados"].Value = totalProcesados;
        Dts.Variables["User::TotalValidos"].Value = totalValidos;
        Dts.Variables["User::TotalRechazados"].Value = totalRechazados;

        Dts.TaskResult = (int)ScriptResults.Success;
    } catch (Exception ex) 
    {
        using (StreamWriter sw = File.CreateText(Dts.Variables["User::FolderError"].Value.ToString() + "ErrorLog.log"))
        {
            sw.WriteLine(ex.ToString());
            Dts.TaskResult = (int)ScriptResults.Failure;
        }
    }

    
}


//  INSERTAR REGISTRO LIMPIO
private void InsertarRegistroLimpio(int clienteIdOriginal, string dpi, string nit, string telefono, string direccion, string tablaDestino)
{
    SqlConnection nuevaConexion = new SqlConnection();
    nuevaConexion = (SqlConnection)(Dts.Connections["PILOTUY.prueba"].AcquireConnection(Dts.Transaction) as SqlConnection);
    
    string query = $@"INSERT INTO {tablaDestino} (cliente_id_original, dpi, nit, telefono, direccion)  VALUES (@clienteId, @dpi, @nit, @telefono, @direccion)";

    SqlCommand command = new SqlCommand(query, nuevaConexion);
    command.Parameters.AddWithValue("@clienteId", clienteIdOriginal);
    command.Parameters.AddWithValue("@dpi", dpi);
    command.Parameters.AddWithValue("@nit", nit);
    command.Parameters.AddWithValue("@telefono", telefono);
    command.Parameters.AddWithValue("@direccion", direccion ?? "");
    command.ExecuteNonQuery();
}

// Metodos de limpieza
private string LimpiarDPI(string dpi, Regex dpiRegex)
{
    if (string.IsNullOrEmpty(dpi)) return null;
    string limpio = dpi.Replace(" ", "").Replace("-", "").Replace(".", "");
    return dpiRegex.IsMatch(limpio) ? limpio : null;
}

private string LimpiarNIT(string nit, Regex nitRegex)
{
    if (string.IsNullOrEmpty(nit)) return null;
    string limpio = nit.Replace(" ", "").Replace("-", "").Replace(".", "");
    return nitRegex.IsMatch(limpio) ? limpio : null;
}

private string LimpiarTelefono(string telefono, Regex telefonoRegex)
{
    if (string.IsNullOrEmpty(telefono)) return null;
    string limpio = telefono.Replace(" ", "")
                           .Replace("-", "")
                           .Replace("(", "")
                           .Replace(")", "")
                           .Replace("+502", ""); 
    return telefonoRegex.IsMatch(limpio) ? limpio : null;
}

private string LimpiarDireccion(string direccion)
{
    if (string.IsNullOrEmpty(direccion)) return null;
    string limpio = Regex.Replace(direccion.Trim(), @"\s+", " ");
    return System.Globalization.CultureInfo.CurrentCulture.TextInfo.ToTitleCase(limpio.ToLower());
}
```

- **Data Flow Task:**

Por medio de este flujo de datos, se procede a cargar los datos limpios de la tabla temporal con los datos, y se procede a cargar dichos datos a la tabla destino. 