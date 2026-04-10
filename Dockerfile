FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

# Install dbt-duckdb (includes dbt-core + duckdb)
RUN pip install --no-cache-dir dbt-duckdb

# Set up app directory preserving the relative path structure
# profiles.yml references ../database/ from dbt_transforms/
WORKDIR /app

# Copy the full environment
COPY . /app/

# Install dbt packages
WORKDIR /app/dbt_transforms
RUN dbt deps

# Default working directory for tasks
WORKDIR /app/dbt_transforms

CMD ["/bin/bash"]
