# Healthcare Data Warehouse - DBT Project

## Overview
This project translates a food delivery data warehouse into a **healthcare domain data warehouse** using **dbt (data build tool)** with **DuckDB** as the database engine. The architecture follows a **microservices pattern** where each healthcare domain runs as an independent service.

## Project Structure
```
healthcare-dbt/
├── api/                          # FastAPI microservice files
│   ├── gateway.py                # API gateway - routes requests to services
│   ├── patient_service.py        # Patient microservice
│   ├── provider_service.py       # Provider microservice
│   ├── encounter_service.py      # Encounter/appointment microservice
│   ├── claims_service.py         # Claims microservice
│   └── facility_service.py       # Hospital/facility microservice
├── database/
│   └── healthcare.duckdb      # Reference DuckDB database
├── dbt_transforms/
│   └── models/
│       ├── staging/              # Raw data views
│       ├── intermediate/         # Business logic transformations
│       ├── marts/                # Final analytical tables
│       └── data_quality/         # Data quality checks
├── docker-compose.yml            # Orchestrates all microservices
├── Dockerfile.patient            # Patient service container
├── Dockerfile.provider           # Provider service container
├── Dockerfile.encounter          # Encounter service container
├── Dockerfile.claims             # Claims service container
├── Dockerfile.facility           # Facility service container
└── Dockerfile.gateway            # API gateway container
```

## Microservices Architecture

Each healthcare domain is an independent microservice running in its own Docker container:

| Service | Port | Responsibility |
|---|---|---|
| API Gateway | 8000 | Routes requests to correct service |
| Patient Service | 8001 | Patient demographics, medical conditions, insurance |
| Provider Service | 8002 | Provider profiles, ratings, availability |
| Encounter Service | 8003 | Appointments, booking, scheduling |
| Claims Service | 8004 | Insurance claims, billing, payments |
| Facility Service | 8005 | Hospitals, departments, operations |

## Domain Translation

This project translates the food delivery domain to healthcare:

| Food Delivery | Healthcare |
|---|---|
| Customer | Patient |
| Driver | Provider (Doctor/Nurse) |
| Restaurant | Hospital/Clinic |
| Order | Appointment |
| Payment | Insurance Claim |
| Delivery | Referral |
| Promotions | Insurance Plans |
| Support | Grievances |
| Marketing | Outreach |

## DBT Layer Architecture

### Staging Layer
- Raw data views with minimal transformation
- Source definitions for all raw tables
- One folder per domain (patient, provider, appointments, claims, hospital, etc.)

### Intermediate Layer
- Business logic transformations
- Joins across related tables
- Calculated metrics and KPIs
- Risk stratification and segmentation

### Marts Layer
- Final analytical tables
- Dimension tables (dim_patient, dim_provider, dim_hospital)
- Fact tables (fct_appointments, fct_claims, fct_patient_health_outcomes)
- KPIs, leaderboards and scorecards

### Data Quality Layer
- Completeness checks
- Validity checks
- Freshness checks
- Uniqueness checks
- Consistency checks

## Key Healthcare Concepts Implemented

### Patient Domain
- Patient demographics and risk stratification
- Medical conditions with ICD codes
- Insurance subscription management
- Patient health outcomes tracking
- Care program enrollment

### Provider Domain
- Provider profiles with NPI numbers
- Medical specialty and sub-specialty
- Availability and scheduling
- Performance metrics and ratings

### Appointments Domain
- Full appointment lifecycle tracking
- Booking channel analysis
- Wait time metrics
- No-show rate tracking
- Follow-up management

### Claims Domain
- Insurance claim processing
- ICD and CPT medical coding
- Claim denial tracking and analysis
- Adjudication metrics
- Patient financial responsibility

### Hospital Domain
- Facility capacity management
- Department operations
- Utilisation rate tracking
- Performance tier classification

## Running the Project

### With Docker Compose
```bash
docker-compose up --build
```

### Individual Services
```bash
# Patient service
docker build -f Dockerfile.patient -t patient-service .
docker run -p 8001:8001 patient-service

# Provider service
docker build -f Dockerfile.provider -t provider-service .
docker run -p 8002:8002 provider-service
```

### Locally via Python (Virtual Environment)
To run all microservices locally on `127.0.0.1` and orchestrate them via `uvicorn` processes:
```powershell
$env:PYTHONIOENCODING="utf-8"
python run_services.py
```

### Running dbt
```bash
cd dbt_transforms
dbt deps
dbt run
dbt test
```

## API Endpoints

Each service exposes these endpoints:

```
GET  /{service}/health          # Health check

Data Retrieval Endpoints:
GET  /patients/patients         # Fetch list of patients from DuckDB marts (Via gateway)
GET  /patients/patients/{id}    # Fetch single patient profile
GET  /providers/providers       # Fetch list of providers from DuckDB marts (Via gateway)
GET  /providers/providers/{id}  # Fetch single provider profile

DBT Execution Endpoints:
POST /{service}/run             # Run all dbt models
POST /{service}/run/staging     # Run staging models only
POST /{service}/run/intermediate # Run intermediate models only
POST /{service}/run/marts       # Run marts models only
POST /{service}/test            # Run dbt tests
```

```bash
curl -X POST http://127.0.0.1:8000/patients/run
curl -X GET  http://127.0.0.1:8000/providers/providers
curl -X GET  http://127.0.0.1:8000/providers/health
```

## Data Quality Checks

The project includes automated data quality checks for:
- **Completeness** — missing critical fields like patient_id, icd_code
- **Validity** — invalid age ranges, bad email formats, wrong ICD codes
- **Freshness** — data not updated within expected timeframe
- **Uniqueness** — duplicate patient records, duplicate claims
- **Consistency** — claim amounts that don't match line items

## Key KPIs

| KPI | Description |
|---|---|
| Patient Satisfaction Score | Average patient rating across all providers |
| Appointment Completion Rate | % of appointments completed vs no-shows |
| Claim Denial Rate | % of insurance claims denied |
| Patient Retention Rate | % of patients with repeat visits |
| Provider Utilisation | Appointments per provider per month |
| Grievance Resolution Time | Average days to resolve patient complaints |

## Technology Stack
- **dbt** — data transformation
- **DuckDB** — analytical database
- **FastAPI** — microservice APIs
- **Docker** — containerisation
- **Python 3.11** — runtime

## Author
Healthcare DBT Project — translated from food delivery domain
