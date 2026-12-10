#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v docker >/dev/null 2>&1; then
  echo "ERREUR: Docker n'est pas installé ou n'est pas dans le PATH." >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "ERREUR: le plugin Docker Compose V2 est introuvable." >&2
  exit 1
fi

cd "$ROOT_DIR"
docker compose config --quiet
