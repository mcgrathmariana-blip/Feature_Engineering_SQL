
-- =====================================================
-- PROYECTO: FEATURE ENGINEERING CON SQL ANALITICO
-- Objetivo: Construir features de comportamiento
-- para predecir el abandono de clientes (Churn).
-- =====================================================

-- 1. LIMPIEZA Y PREPARACION DE LOS DATOS

WITH ventas_limpias AS (

    SELECT
        CAST(CustomerID AS BIGINT) AS customer_id,
        InvoiceNo AS order_id,

        TRY_STRPTIME(
            CAST(InvoiceDate AS VARCHAR),
            '%m/%d/%Y %H:%M'
        ) AS order_date,

        CAST(Quantity AS DOUBLE) * CAST(UnitPrice AS DOUBLE)
            AS amount

    FROM read_csv_auto('data/online_retail.csv')

    WHERE
        CustomerID IS NOT NULL
        AND InvoiceNo NOT LIKE 'C%'
        AND Quantity > 0
        AND UnitPrice > 0
),

-- 2. CALCULO DE METRICAS RFM

metricas_rfm AS (

    SELECT
        customer_id,

        -- Recency: dias desde la ultima compra
        DATE_DIFF(
            'day',
            CAST(MAX(order_date) AS DATE),
            DATE '2011-12-10'
        ) AS recency,

        -- Frequency: cantidad de pedidos unicos
        COUNT(DISTINCT order_id) AS frequency,

        -- Monetary: gasto total acumulado
        ROUND(SUM(amount), 2) AS monetary

    FROM ventas_limpias

    GROUP BY customer_id
),

-- 3. GASTO MENSUAL POR CLIENTE

gasto_mensual AS (

    SELECT
        customer_id,
        DATE_TRUNC('month', order_date)::DATE AS order_month,
        SUM(amount) AS monthly_spend

    FROM ventas_limpias

    GROUP BY
        customer_id,
        DATE_TRUNC('month', order_date)::DATE
),

-- 4. GENERACION DE CALENDARIO MENSUAL

calendario AS (

    SELECT
        UNNEST(
            GENERATE_SERIES(
                DATE '2010-12-01',
                DATE '2011-12-01',
                INTERVAL 1 MONTH
            )
        )::DATE AS order_month
),

clientes AS (

    SELECT DISTINCT customer_id
    FROM ventas_limpias
),

-- 5. COMPLETAR MESES SIN COMPRAS

historial_mensual AS (

    SELECT
        c.customer_id,
        cal.order_month,
        COALESCE(g.monthly_spend, 0) AS monthly_spend

    FROM clientes c

    CROSS JOIN calendario cal

    LEFT JOIN gasto_mensual g
        ON c.customer_id = g.customer_id
        AND cal.order_month = g.order_month
),

-- 6. FUNCIONES DE VENTANA

tendencias AS (

    SELECT
        customer_id,
        order_month,
        monthly_spend,

        -- Gasto del mes anterior
        LAG(monthly_spend, 1, 0) OVER (
            PARTITION BY customer_id
            ORDER BY order_month
        ) AS previous_month_spend,

        -- Promedio historico de los meses anteriores
        AVG(monthly_spend) OVER (
            PARTITION BY customer_id
            ORDER BY order_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS historical_avg

    FROM historial_mensual
),

-- 7. CALCULO DEL TREND

trend_final AS (

    SELECT
        customer_id,

        -- Gasto del mes anterior
        previous_month_spend,

        -- Diferencia entre gasto de diciembre
        -- y promedio historico anterior
        ROUND(
            monthly_spend - COALESCE(historical_avg, 0),
            2
        ) AS trend

    FROM tendencias

    WHERE order_month = DATE '2011-12-01'
)

-- 8. DATASET FINAL DE FEATURES

SELECT
    r.customer_id,
    r.recency,
    r.frequency,
    r.monetary,

    COALESCE(t.trend, 0) AS trend,

    COALESCE(t.previous_month_spend, 0)
        AS previous_month_spend

FROM metricas_rfm r

LEFT JOIN trend_final t
    ON r.customer_id = t.customer_id

ORDER BY r.customer_id;
