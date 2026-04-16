from fastapi import FastAPI, Request, HTTPException
import httpx
import os

app = FastAPI(title="Healthcare Microservices DBT API Gateway")

# Service registry - uses environment variables if available (for Docker), otherwise falls back to localhost
SERVICES = {
    "patients":   os.environ.get("PATIENT_SERVICE_URL",   "http://127.0.0.1:8001"),
    "providers":  os.environ.get("PROVIDER_SERVICE_URL",  "http://127.0.0.1:8002"),
    "encounters": os.environ.get("ENCOUNTER_SERVICE_URL", "http://127.0.0.1:8003"),
    "claims":     os.environ.get("CLAIMS_SERVICE_URL",    "http://127.0.0.1:8004"),
    "facilities": os.environ.get("FACILITY_SERVICE_URL",  "http://127.0.0.1:8005"),
}

@app.get("/health")
async def health():
    return {"status": "ok", "service": "gateway"}

@app.api_route("/{service}/{path:path}", methods=["GET", "POST", "PUT", "DELETE"])
async def route_request(service: str, path: str, request: Request):
    if service not in SERVICES:
        raise HTTPException(
            status_code=404,
            detail=f"Service '{service}' not found. Available: {list(SERVICES.keys())}"
        )

    target_url = f"{SERVICES[service]}/{path}"

    async with httpx.AsyncClient() as client:
        try:
            response = await client.request(
                method=request.method,
                url=target_url,
                headers=dict(request.headers),
                content=await request.body(),
                params=request.query_params,
                timeout=30.0
            )
            return response.json()
        except httpx.ConnectError:
            raise HTTPException(
                status_code=503,
                detail=f"Service '{service}' is unavailable"
            )
