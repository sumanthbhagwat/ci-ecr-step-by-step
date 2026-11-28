# 1. Start from official lightweight Python 3.12 (Debian Bookworm stable)
FROM python:3.12-slim-bookworm

# 2. Create a non-root user for container security
RUN useradd -m appuser

# 3. Set working folder inside container
WORKDIR /app

# 4. Copy dependencies first (for Docker layer caching) and install
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 5. Copy application code and switch to non-root user
COPY app.py .
USER appuser

# 6. Expose port 8000 and run FastAPI with Uvicorn
EXPOSE 8000
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
