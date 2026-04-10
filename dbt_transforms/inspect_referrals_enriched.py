import duckdb

DB_PATH = r'C:\Users\DELL\OneDrive\Documents\healthcare-dbt-new\healthcare-dbt\database\food_delivery.duckdb'
con = duckdb.connect(DB_PATH, read_only=True)

tables = {
    'stg_patient__patient_addresses': 'dev_staging',
    'stg_hospital__hospital_locations': 'dev_staging',
    'stg_patient__patient_provider_ratings': 'dev_staging',
    'stg_provider__providers': 'dev_staging',
}

for table, schema in tables.items():
    print(f"\n{'='*60}")
    print(f"{schema}.{table}")
    print('='*60)
    cols = con.execute(f"""
        SELECT column_name, data_type
        FROM information_schema.columns
        WHERE table_schema = '{schema}'
        AND table_name = '{table}'
        ORDER BY ordinal_position
    """).fetchdf()
    print(cols.to_string())

con.close()
