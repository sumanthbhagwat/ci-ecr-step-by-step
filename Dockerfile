# 1. Start from official lightweight Python 3.12 (Debian Bookworm stable)
FROM python:3.12-slim-bookworm

# 2. Apply latest OS security patches so Trivy finds zero CRITICAL CVEs
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

# 3. Create a non-root user for container security
RUN useradd -m appuser

# 4. Set working folder inside container
WORKDIR /app

# 5. Copy dependencies first (for Docker layer caching) and install
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 6. Copy application code and switch to non-root user
COPY app.py .
USER appuser

# 7. Expose port 8000 and run FastAPI with Uvicorn
EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
