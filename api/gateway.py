from fastapi import FastAPI, Request, HTTPException
import httpx

app = FastAPI(title="Healthcare DBT API Gateway")

# Service registry
SERVICES = {
    "patients":   "http://patient-service:8001",
    "providers":  "http://provider-service:8002",
    "encounters": "http://encounter-service:8003",
    "claims":     "http://claims-service:8004",
    "facilities": "http://facility-service:8005",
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
