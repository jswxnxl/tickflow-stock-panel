# =====================================================
# Render-optimized Dockerfile (pre-built frontend)
# Skips Node.js build — much faster than Dockerfile.hf
# =====================================================
FROM python:3.11-slim

WORKDIR /app

# Install uv
RUN pip install --no-cache-dir uv

# Copy backend deps and install
COPY backend/pyproject.toml backend/uv.lock* ./
COPY README.md /app/README.md
RUN uv sync --no-dev

# Copy backend source
COPY backend/app ./app
COPY tiers.yaml /app/tiers.yaml

# Copy PRE-BUILT frontend (no Node.js needed!)
COPY frontend/dist ./static

# Create data directory
RUN mkdir -p /app/data

ENV STATIC_DIR=/app/static \
    TIERS_YAML=/app/tiers.yaml \
    DATA_DIR=/app/data \
    PYTHONPATH=/app \
    TZ=Asia/Shanghai \
    HOST=0.0.0.0 \
    PORT=7860

EXPOSE 7860
CMD ["uv", "run", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "7860"]
