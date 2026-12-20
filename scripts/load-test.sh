#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://app.localtest.me:8080}"
DURATION="${DURATION:-90}"

echo "Generating load against ${BASE_URL} for ${DURATION}s..."
end=$((SECONDS + DURATION))

while [ "$SECONDS" -lt "$end" ]; do
  for _ in $(seq 1 20); do
  curl -fsS "${BASE_URL}/api/items" >/dev/null &
  curl -fsS "${BASE_URL}/api/items/1" >/dev/null &
  done
  wait || true
done

echo "Load finished. Check HPA with: kubectl get hpa -n devops-pf -w"