#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://app.localtest.me:8080}"
DURATION="${DURATION:-90}"

HEALTH_URL="${BASE_URL%/}/health"
if ! curl -4 -fsS --connect-timeout 5 "${HEALTH_URL}" >/dev/null; then
  echo "ERROR: no hay respuesta en ${HEALTH_URL}." >&2
  echo "Corré make up y probá: curl -4 -fsS \"http://127.0.0.1:8080/health\" -H \"Host: app.localtest.me\"" >&2
  exit 1
fi

echo "Generating load against ${BASE_URL} for ${DURATION}s..."
end=$((SECONDS + DURATION))

while [ "$SECONDS" -lt "$end" ]; do
  for _ in $(seq 1 20); do
  curl -4 -fsS "${BASE_URL}/api/items" >/dev/null &
  curl -4 -fsS "${BASE_URL}/api/items/1" >/dev/null &
  done
  wait || true
done

echo "Load finished. Check HPA with: kubectl get hpa -n devops-pf -w"