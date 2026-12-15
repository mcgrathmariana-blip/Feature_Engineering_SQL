# Ingeniería de Features con SQL Analítico Avanzado

## Descripción del proyecto

Este proyecto desarrolla un proceso de ingeniería de características (Feature Engineering) utilizando SQL analítico avanzado y DuckDB sobre un dataset de transacciones de e-commerce.

El objetivo es transformar datos transaccionales en un conjunto de variables de comportamiento por cliente, que puedan utilizarse posteriormente como entrada para un modelo de Machine Learning orientado a la predicción de abandono de clientes (Churn).

Se implementan métricas clásicas de comportamiento RFM (Recency, Frequency y Monetary), junto con una variable de tendencia de gasto (Trend) y el gasto del mes anterior.

## Dataset utilizado

Se utiliza el dataset **Online Retail**, que contiene transacciones de un comercio electrónico correspondientes al período comprendido entre diciembre de 2010 y diciembre de 2011.

El archivo original contiene 541.909 registros y las siguientes columnas principales:

- `InvoiceNo`: identificador de factura o pedido.
- `StockCode`: código del producto.
- `Description`: descripción del producto.
- `Quantity`: cantidad comprada.
- `InvoiceDate`: fecha y hora de la transacción.
- `UnitPrice`: precio unitario.
- `CustomerID`: identificador del cliente.
- `Country`: país del cliente.

**Importante:** El archivo original `online_retail.csv` no está incluido en el repositorio debido a su tamaño. Para ejecutar el proyecto, es necesario descargarlo desde la siguiente fuente:

**Fuente del dataset:** [Online Retail Dataset](https://github.com/dbdmg/data-science-lab/raw/master/datasets/online_retail.csv).

Una vez descargado, guardar el archivo con el nombre `online_retail.csv` dentro de la carpeta `data/`.

La ruta esperada es:

`data/online_retail.csv`

## Tecnologías utilizadas

- Python
- DuckDB
- SQL
- Pandas

## Estructura del proyecto

```text
Feature_Engineering_SQL/
│
├── data/
│   └── customer_features.csv
│
├── sql/
│   └── features.sql
│
├── main.py
├── requirements.txt
├── README.md
└── .gitignore
```

**Nota:** El archivo original `online_retail.csv` debe descargarse por separado y colocarse dentro de `data/` antes de ejecutar el proyecto.

## Preparación y limpieza de datos

Antes de generar las variables, se aplican los siguientes criterios:

- Se excluyen los registros sin identificador de cliente (`CustomerID`).
- Se excluyen las facturas canceladas, identificadas mediante el prefijo C en `InvoiceNo`.
- Se descartan las cantidades iguales o inferiores a cero.
- Se descartan los precios unitarios iguales o inferiores a cero.
- Se convierte el campo `InvoiceDate` a formato fecha y hora.
- Se calcula el importe de cada línea multiplicando `Quantity` por `UnitPrice`.

Estas transformaciones permiten trabajar con transacciones válidas y evitar distorsiones en las métricas de comportamiento.

## Features generadas

Las variables se calculan a nivel de cliente.

### 1. Recency

Mide la cantidad de días transcurridos desde la última compra de cada cliente.

Se calcula utilizando `DATE_DIFF()` y tomando como fecha de referencia el 10 de diciembre de 2011.

Un valor bajo indica una compra reciente, mientras que un valor elevado puede representar una menor actividad del cliente.

### 2. Frequency

Representa la cantidad de pedidos únicos realizados por cada cliente.

Se calcula mediante `COUNT(DISTINCT InvoiceNo)`.

Permite identificar la frecuencia de compra y distinguir clientes recurrentes de aquellos que realizaron pocas transacciones.

### 3. Monetary

Representa el gasto total acumulado por cliente.

Se calcula sumando el importe de cada línea de compra:

`Quantity * UnitPrice`

Permite identificar el valor monetario que cada cliente aporta al comercio.

### 4. Trend

Mide la diferencia entre el gasto registrado en diciembre de 2011 y el promedio mensual histórico de los meses anteriores.

Se calcula mediante la función de ventana `AVG() OVER`, utilizando `PARTITION BY customer_id` para separar el historial de cada cliente.

La fórmula utilizada es:

`Trend = Gasto de diciembre - Promedio histórico mensual`

Un resultado positivo indica un gasto superior al promedio histórico, mientras que uno negativo refleja una disminución.

### 5. Previous Month Spend

Representa el gasto del mes anterior al período analizado (noviembre de 2011).

Se obtiene mediante la función de ventana `LAG()`, que permite recuperar el valor correspondiente al mes anterior dentro del historial de cada cliente.

Esta variable permite observar cambios recientes en el comportamiento de compra.

## Funciones SQL analíticas utilizadas

El proyecto implementa funciones y operaciones SQL avanzadas:

- `DATE_DIFF()`: cálculo de días transcurridos entre fechas.
- `DATE_TRUNC()`: agrupación de transacciones por mes.
- `COUNT(DISTINCT)`: conteo de pedidos únicos.
- `SUM()`: cálculo de importes acumulados.
- `LAG() OVER`: recuperación del gasto del mes anterior.
- `AVG() OVER`: cálculo del promedio histórico mediante funciones de ventana.
- `PARTITION BY`: separación de los cálculos por cliente.
- `COALESCE()`: reemplazo de valores nulos por cero.
- `CROSS JOIN` y `LEFT JOIN`: generación de un calendario mensual y combinación de información.

También se utilizan expresiones CTE (`WITH`) para organizar las transformaciones en etapas y mejorar la legibilidad de las consultas.

## Validación del dataset final

Se realizaron controles sobre el conjunto de features generado.

Resultados obtenidos:

| Indicador | Resultado |
|---|---:|
| Clientes procesados | 4.338 |
| Clientes duplicados | 0 |
| Valores nulos | 0 |
| Recency negativos | 0 |
| Frequency no positivos | 0 |
| Monetary no positivos | 0 |

También se incorporó una validación adicional para verificar la correcta interpretación de las fechas del dataset original mediante `TRY_STRPTIME()`. La ejecución confirmó que no existen fechas inválidas (0 registros).

El dataset final contiene un registro por cliente y seis columnas: un identificador y cinco variables de comportamiento.

## Consideraciones y limitaciones

- El período de análisis finaliza el 9 de diciembre de 2011.
- La fecha de referencia para Recency es el 10 de diciembre de 2011.
- Diciembre de 2011 es un período parcial, por lo que el Trend debe interpretarse teniendo en cuenta que compara un mes incompleto con promedios de meses anteriores.
- Los clientes sin identificador y las transacciones canceladas o con valores negativos se excluyen del análisis.
- Las variables generadas constituyen una base para futuros modelos predictivos de Churn, pero no representan por sí mismas una clasificación de abandono.

## Ejecución del proyecto

Para ejecutar el proyecto localmente, seguir estos pasos:

### 1. Clonar o descargar el repositorio

### 2. Descargar el dataset original

Descargar el archivo `online_retail.csv` y colocarlo dentro de la carpeta `data/`.

La ruta esperada es:

`data/online_retail.csv`

### 3. Crear un entorno virtual

```bash
python -m venv venv
```

### 4. Activar el entorno virtual

En Windows PowerShell:

```powershell
.\venv\Scripts\Activate.ps1
```

### 5. Instalar las dependencias

```bash
pip install -r requirements.txt
```

### 6. Ejecutar el proyecto

```bash
python main.py
```

El programa ejecuta las consultas SQL almacenadas en `sql/features.sql`, muestra los resultados y genera el archivo `data/customer_features.csv`.

## Resultado final

Se construyó un dataset analítico con 4.338 clientes y variables de comportamiento listas para ser utilizadas en futuras etapas de Machine Learning.

El proyecto demuestra cómo utilizar SQL analítico avanzado para transformar datos transaccionales en características útiles para el análisis del comportamiento de clientes.
