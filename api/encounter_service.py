import subprocess
from fastapi import FastAPI, HTTPException

app = FastAPI(title="Encounter Service")

def run_dbt(select: str):
    result = subprocess.run(
        ["dbt", "run", "--select", select, "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return result.returncode == 0, result.stdout, result.stderr

@app.get("/health")
async def health():
    return {"status": "ok", "service": "encounter"}

@app.post("/run")
async def run_all():
    success, stdout, stderr = run_dbt("staging.encounters intermediate.encounters marts.encounter")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/staging")
async def run_staging():
    success, stdout, stderr = run_dbt("staging.encounters")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/intermediate")
async def run_intermediate():
    success, stdout, stderr = run_dbt("intermediate.encounters")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/run/marts")
async def run_marts():
    success, stdout, stderr = run_dbt("marts.encounter")
    if not success:
        raise HTTPException(status_code=500, detail=stderr)
    return {"status": "success", "output": stdout}

@app.post("/test")
async def run_tests():
    result = subprocess.run(
        ["dbt", "test", "--select", "staging.encounters intermediate.encounters marts.encounter", "--project-dir", "dbt_transforms", "--profiles-dir", "dbt_transforms"],
        capture_output=True, text=True
    )
    return {"status": "success" if result.returncode == 0 else "failed", "output": result.stdout}
