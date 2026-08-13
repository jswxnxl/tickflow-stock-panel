# =====================================================
# Hugging Face Spaces Dockerfile for TickFlow Stock Panel
# Simplified: no Codex CLI, no stock-sdk, international mirrors
# Port: 7860 (HF Spaces default)
# =====================================================

# === Stage 1: Frontend build ===
FROM node:20-alpine AS frontend-builder
WORKDIR /build
RUN npm install -g pnpm@9
COPY frontend/package.json frontend/pnpm-lock.yaml* ./
RUN pnpm install --frozen-lockfile || pnpm install
COPY frontend/ ./
RUN pnpm build

# === Stage 2: Python runtime ===
FROM python:3.11-slim AS runtime
WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends tesseract-ocr tesseract-ocr-eng \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir uv

COPY README.md /app/README.md
COPY backend/pyproject.toml backend/uv.lock* ./
RUN uv sync --no-dev

COPY backend/app ./app
COPY tiers.yaml /app/tiers.yaml

# Frontend static files
COPY --from=frontend-builder /build/dist ./static

# Create data directory
RUN mkdir -p /app/data

ENV STATIC_DIR=/app/static \
    TIERS_YAML=/app/tiers.yaml \
    DATA_DIR=/app/data \
    PYTHONPATH=/app \
    TZ=Asia/Shanghai \
    PORT=7860

EXPOSE 7860
CMD ["uv", "run", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "7860"]