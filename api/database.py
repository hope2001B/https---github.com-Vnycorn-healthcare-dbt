import duckdb
import os
from typing import Generator

# Path to the actual compiled duckdb file
DB_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), "database", "healthcare.duckdb")

def get_db() -> Generator[duckdb.DuckDBPyConnection, None, None]:
    """
    FastAPI dependency that yields a thread-safe connection to the DuckDB database.
    Running in read-only mode to prevent write locks, as dbt is the sole writer.
    """
    conn = None
    try:
        # read_only mode allows multiple concurrent readers
        conn = duckdb.connect(DB_PATH, read_only=True)
        yield conn
    finally:
        if conn:
            conn.close()

def query_to_dicts(conn: duckdb.DuckDBPyConnection, query: str, params: list = None) -> list[dict]:
    """
    Helper function to execute a query and return results as a list of dictionaries.
    """
    if params:
        conn.execute(query, params)
    else:
        conn.execute(query)
    
    # fetchall() returns list of tuples, description contains column names
    columns = [col[0] for col in conn.description]
    results = [dict(zip(columns, row)) for row in conn.fetchall()]
    return results
