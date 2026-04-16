import subprocess
import time
import sys
import os
import signal

# Configuration
# Using sys.executable allows us to use the current Python interpreter
# to run modules like uvicorn reliably.
PYTHON_EXE = sys.executable

# Ensure the .venv\Scripts folder is in the PATH for dbt execution
VENV_SCRIPTS = os.path.dirname(PYTHON_EXE)
os.environ["PATH"] = VENV_SCRIPTS + os.pathsep + os.environ.get("PATH", "")

# Ensure the current directory is in PYTHONPATH for modular imports (api.xxx)
os.environ["PYTHONPATH"] = "."

SERVICES = [
    {"name": "Gateway",    "module": "api.gateway:app",          "port": 8000},
    {"name": "Patient",    "module": "api.patient_service:app",   "port": 8001},
    {"name": "Provider",   "module": "api.provider_service:app",  "port": 8002},
    {"name": "Encounter",  "module": "api.encounter_service:app", "port": 8003},
    {"name": "Claims",     "module": "api.claims_service:app",    "port": 8004},
    {"name": "Facility",   "module": "api.facility_service:app",  "port": 8005},
]

processes = []

def signal_handler(sig, frame):
    print("\nStopping all services...")
    for p, name in processes:
        p.terminate()
    sys.exit(0)

signal.signal(signal.SIGINT, signal_handler)

def main():
    print("🚀 Starting Healthcare Microservices (Local Mode)...")
    print("Press Ctrl+C to stop all services.\n")

    for service in SERVICES:
        print(f"Starting {service['name']} on port {service['port']}...")
        
        # Start uvicorn as a python module to avoid PATH issues
        # Changed host to 127.0.0.1 for better Windows compatibility
        p = subprocess.Popen([
            PYTHON_EXE, 
            "-m", "uvicorn",
            service['module'], 
            "--host", "127.0.0.1", 
            "--port", str(service['port']),
            "--no-access-log"
        ], env=os.environ.copy())
        
        processes.append((p, service['name']))
        time.sleep(1) # Small delay to avoid port binding race conditions

    print("\n✅ All services are running!")
    print(f"Gateway is available at: http://127.0.0.1:8000")
    print("Check the terminal for logs.\n")

    # Keep script alive with a visual heartbeat
    start_time = time.time()
    try:
        while True:
            time.sleep(10)
            uptime = int(time.time() - start_time)
            # print(f"💓 Heartbeat: Services have been active for {uptime}s...")
            
            # Check if any process died
            for p, name in processes:
                if p.poll() is not None:
                    print(f"⚠️ Service '{name}' stopped unexpectedly!")
                    signal_handler(None, None)
    except KeyboardInterrupt:
        signal_handler(None, None)

if __name__ == "__main__":
    main()
