import duckdb

DB_PATH = r'C:\Users\DELL\OneDrive\Documents\healthcare-dbt-new\healthcare-dbt\database\food_delivery.duckdb'

con = duckdb.connect(DB_PATH, read_only=True)

# 1. List all schemas
print("=" * 60)
print("SCHEMAS:")
print("=" * 60)
schemas = con.execute("SELECT schema_name FROM information_schema.schemata ORDER BY 1").fetchdf()
print(schemas.to_string())

# 2. Get columns for app_events
print("\n" + "=" * 60)
print("COLUMNS IN app_events:")
print("=" * 60)
cols = con.execute("""
    SELECT table_schema, column_name, data_type, ordinal_position
    FROM information_schema.columns
    WHERE table_name = 'app_events'
    ORDER BY ordinal_position
""").fetchdf()
print(cols.to_string())

# 3. Also find profiles.yml
import os
for root, dirs, files in os.walk(r'C:\Users\DELL\OneDrive\Documents\healthcare-dbt-new'):
    for f in files:
        if f == 'profiles.yml' or f == 'dbt_project.yml':
            print(f"\nFOUND: {os.path.join(root, f)}")

con.close()
print("\nDone.")
