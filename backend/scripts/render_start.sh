#!/bin/sh
set -eu

mkdir -p "${MODEL_DIR:-data/models}"
WEIGHTS="${MODEL_DIR:-data/models}/disease.pt"
TEMPERATURE="${MODEL_DIR:-data/models}/disease_temperature.json"

if [ ! -f "$WEIGHTS" ]; then
  if [ -z "${MODEL_URL:-}" ]; then
    echo "disease.pt missing and MODEL_URL is unset." >&2
    echo "Upload weights to a URL (or Supabase Storage) and set MODEL_URL." >&2
    exit 1
  fi
  echo "Downloading disease.pt from MODEL_URL…"
  curl -fsSL "$MODEL_URL" -o "$WEIGHTS"
fi

if [ ! -f "$TEMPERATURE" ] && [ -n "${MODEL_TEMPERATURE_URL:-}" ]; then
  echo "Downloading disease_temperature.json…"
  curl -fsSL "$MODEL_TEMPERATURE_URL" -o "$TEMPERATURE"
fi

PORT="${PORT:-8000}"
exec uvicorn app.main:app --host 0.0.0.0 --port "$PORT"
