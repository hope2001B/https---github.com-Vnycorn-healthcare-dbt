import subprocess
from fastapi import FastAPI, HTTPException, Depends
from api.database import get_db, query_to_dicts
import duckdb

app = FastAPI(title="Provider Service")

def run_dbt(select: str):
    result = subprocess.run(
        ["dbt", "run", "--select", select, "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return result.returncode == 0, result.stdout, result.stderr

@app.get("/health")
async def health():
    return {"status": "ok", "service": "provider"}

@app.get("/providers")
async def get_providers(limit: int = 100, offset: int = 0, db: duckdb.DuckDBPyConnection = Depends(get_db)):
    try:
        query = "SELECT * FROM dev_marts.dim_provider_core LIMIT ? OFFSET ?"
        providers = query_to_dicts(db, query, [limit, offset])
        return {"data": providers, "meta": {"limit": limit, "offset": offset, "count": len(providers)}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/providers/{provider_id}")
async def get_provider(provider_id: str, db: duckdb.DuckDBPyConnection = Depends(get_db)):
    try:
        query = "SELECT * FROM dev_marts.dim_provider_core WHERE provider_id = ?"
        providers = query_to_dicts(db, query, [provider_id])
        if not providers:
            raise HTTPException(status_code=404, detail="Provider not found")
        return {"data": providers[0]}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/run")
async def run_all():
    success, stdout, stderr = run_dbt("staging.provider intermediate.providers marts.provider")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/staging")
async def run_staging():
    success, stdout, stderr = run_dbt("staging.provider")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/intermediate")
async def run_intermediate():
    success, stdout, stderr = run_dbt("intermediate.providers")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/marts")
async def run_marts():
    success, stdout, stderr = run_dbt("marts.provider")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/test")
async def run_tests():
    result = subprocess.run(
        ["dbt", "test", "--select", "staging.provider intermediate.providers marts.provider", "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return {"status": "success" if result.returncode == 0 else "failed", "output": result.stdout}
