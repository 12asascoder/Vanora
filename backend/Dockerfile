# Sprout Plant Doctor API — Render (Docker).
# Python 3.12 + CPU torch. disease.pt is gitignored; fetch via MODEL_URL at boot
# or bake it into the image when building with a local data/models/ present.
FROM python:3.12-slim-bookworm

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

COPY requirements-app.txt .
RUN pip install --no-cache-dir -U pip \
    && pip install --no-cache-dir -r requirements-app.txt \
    && pip install --no-cache-dir torch torchvision \
        --index-url https://download.pytorch.org/whl/cpu

COPY app ./app
COPY sql ./sql
COPY scripts/render_start.sh ./scripts/render_start.sh
RUN chmod +x ./scripts/render_start.sh \
    && mkdir -p data/models
# Weights stay gitignored — render_start.sh downloads them via MODEL_URL at boot.

ENV PYTHONUNBUFFERED=1
ENV MODEL_DIR=data/models
ENV APP_ENV=production

EXPOSE 8000
CMD ["./scripts/render_start.sh"]
