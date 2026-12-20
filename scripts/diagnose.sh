#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-devops-pf-dev}"
KCFG="${HOME}/.kube/kind-${CLUSTER_NAME}"
INGRESS_PORT="${INGRESS_PORT:-8080}"

echo "=== Herramientas ==="
for cmd in docker kind kubectl terraform helm kustomize; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  OK  $cmd"
  else
    echo "  FALTA  $cmd"
  fi
done

echo ""
echo "=== kind / Docker ==="
if command -v kind >/dev/null 2>&1; then
  kind get clusters || true
else
  echo "  kind no instalado (brew install kind)"
fi
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null | grep -E 'kindest|NAMES' || echo "  Sin contenedores kindest (¿corriste make up?)"

echo ""
echo "=== kubeconfig (${KCFG}) ==="
if [[ -f "${KCFG}" ]]; then
  export KUBECONFIG="${KCFG}"
  kubectl cluster-info 2>/dev/null | head -2 || kubectl cluster-info
  echo ""
  kubectl get pods -n ingress-nginx 2>/dev/null || true
  kubectl get pods,ingress -n devops-pf 2>/dev/null || true
else
  echo "  No existe. Corré: export TF_VAR_grafana_admin_password='...' && make up"
fi

echo ""
echo "=== HTTP puerto ${INGRESS_PORT} ==="
if curl -fsS --connect-timeout 3 "http://127.0.0.1:${INGRESS_PORT}/health" -H "Host: app.localtest.me"; then
  echo ""
  echo "  Ingress OK"
else
  echo "  Sin respuesta en 127.0.0.1:${INGRESS_PORT} (cluster caído, ingress no listo, o make up no terminó)"
fi