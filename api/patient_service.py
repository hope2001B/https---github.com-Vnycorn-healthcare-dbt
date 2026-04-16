import subprocess
from fastapi import FastAPI, HTTPException, Depends
from api.database import get_db, query_to_dicts
import duckdb

app = FastAPI(title="Patient Service")

def run_dbt(select: str):
    result = subprocess.run(
        ["dbt", "run", "--select", select, "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return result.returncode == 0, result.stdout, result.stderr

@app.get("/health")
async def health():
    return {"status": "ok", "service": "patient"}

@app.get("/patients")
async def get_patients(limit: int = 100, offset: int = 0, db: duckdb.DuckDBPyConnection = Depends(get_db)):
    try:
        query = "SELECT * FROM dev_marts.dim_patient_core LIMIT ? OFFSET ?"
        patients = query_to_dicts(db, query, [limit, offset])
        return {"data": patients, "meta": {"limit": limit, "offset": offset, "count": len(patients)}}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/patients/{patient_id}")
async def get_patient(patient_id: str, db: duckdb.DuckDBPyConnection = Depends(get_db)):
    try:
        query = "SELECT * FROM dev_marts.dim_patient_core WHERE patient_id = ?"
        patients = query_to_dicts(db, query, [patient_id])
        if not patients:
            raise HTTPException(status_code=404, detail="Patient not found")
        return {"data": patients[0]}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/run")
async def run_all():
    success, stdout, stderr = run_dbt("staging.patient intermediate.patients marts.patient")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/staging")
async def run_staging():
    success, stdout, stderr = run_dbt("staging.patient")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/intermediate")
async def run_intermediate():
    success, stdout, stderr = run_dbt("intermediate.patients")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/marts")
async def run_marts():
    success, stdout, stderr = run_dbt("marts.patient")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/test")
async def run_tests():
    result = subprocess.run(
        ["dbt", "test", "--select", "staging.patient intermediate.patients marts.patient", "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return {"status": "success" if result.returncode == 0 else "failed", "output": result.stdout}
