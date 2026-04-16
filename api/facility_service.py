import subprocess
from fastapi import FastAPI, HTTPException

app = FastAPI(title="Facility Service")

def run_dbt(select: str):
    result = subprocess.run(
        ["dbt", "run", "--select", select, "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return result.returncode == 0, result.stdout, result.stderr

@app.get("/health")
async def health():
    return {"status": "ok", "service": "facility"}

@app.post("/run")
async def run_all():
    success, stdout, stderr = run_dbt("staging.facility intermediate.facilities marts.facility")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/staging")
async def run_staging():
    success, stdout, stderr = run_dbt("staging.facility")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/intermediate")
async def run_intermediate():
    success, stdout, stderr = run_dbt("intermediate.facilities")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/marts")
async def run_marts():
    success, stdout, stderr = run_dbt("marts.facility")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/test")
async def run_tests():
    result = subprocess.run(
        ["dbt", "test", "--select", "staging.facility intermediate.facilities marts.facility", "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return {"status": "success" if result.returncode == 0 else "failed", "output": result.stdout}
