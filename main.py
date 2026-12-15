
import duckdb

# Conectar con DuckDB
conexion = duckdb.connect()

# Validar fechas del dataset original
fechas_invalidas = conexion.execute("""
    SELECT COUNT(*)
    FROM read_csv_auto('data/online_retail.csv')
    WHERE TRY_STRPTIME(
        CAST(InvoiceDate AS VARCHAR),
        '%m/%d/%Y %H:%M'
    ) IS NULL
""").fetchone()[0]

print("Fechas inválidas:", fechas_invalidas)

# Leer y ejecutar la consulta SQL
with open("sql/features.sql", "r", encoding="utf-8") as archivo:
    consulta_sql = archivo.read()

resultado = conexion.execute(consulta_sql).df()

# Mostrar los primeros registros
print("Dataset de features generado correctamente:")
print(resultado.head(10).to_string(index=False))

# Validaciones
print("\n--- VALIDACION DEL DATASET ---")

print("Cantidad de clientes:", len(resultado))

print("Clientes duplicados:",
      resultado["customer_id"].duplicated().sum())

print("Valores nulos:",
      resultado.isnull().sum().sum())

print("Recency negativos:",
      (resultado["recency"] < 0).sum())

print("Frequency no positivos:",
      (resultado["frequency"] <= 0).sum())

print("Monetary no positivos:",
      (resultado["monetary"] <= 0).sum())

# Guardar el dataset final
resultado.to_csv("data/customer_features.csv", index=False)

print("\nArchivo customer_features.csv guardado correctamente.")



