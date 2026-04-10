import duckdb

DB_PATH = r'C:\Users\DELL\OneDrive\Documents\healthcare-dbt-new\healthcare-dbt\database\food_delivery.duckdb'
con = duckdb.connect(DB_PATH, read_only=True)

print("=== stg_claims__claims columns ===")
cols = con.execute("""
    SELECT column_name, data_type
    FROM information_schema.columns
    WHERE table_schema = 'dev_staging'
    AND table_name = 'stg_claims__claims'
    ORDER BY ordinal_position
""").fetchdf()
print(cols.to_string())

con.close()
