#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLUSTER_NAME="${CLUSTER_NAME:-devops-pf-dev}"
IMAGE="${IMAGE:-devops-pf-api:local}"
TFVARS="${TFVARS:-envs/dev.tfvars}"
INGRESS_PORT="${INGRESS_PORT:-8080}"

# Homebrew en macOS no siempre está en el PATH de scripts no interactivos
if [[ -d /opt/homebrew/bin ]]; then
  PATH="/opt/homebrew/bin:/opt/homebrew/sbin:${PATH}"
fi

missing=()
for cmd in terraform kind helm kustomize docker kubectl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    missing+=("$cmd")
  fi
done
if ((${#missing[@]} > 0)); then
  echo "Faltan herramientas: ${missing[*]}" >&2
  echo "En macOS instalá Terraform desde el tap de HashiCorp y el resto con Homebrew:" >&2
  echo '  brew tap hashicorp/tap' >&2
  echo '  brew install hashicorp/tap/terraform kind helm kustomize kubectl' >&2
  echo "Docker Desktop debe estar instalado y en ejecución." >&2
  exit 127
fi

cd "$ROOT/terraform"
terraform init -input=false
terraform apply -auto-approve -input=false -var-file="$TFVARS"

export KUBECONFIG="${HOME}/.kube/kind-${CLUSTER_NAME}"

cd "$ROOT/app"
docker build -t "$IMAGE" --target runtime .

kind load docker-image "$IMAGE" --name "$CLUSTER_NAME"

cd "$ROOT/k8s"
kustomize edit set image "devops-pf-api=${IMAGE}"
kubectl apply -k .
kubectl rollout status deployment/devops-pf-api -n devops-pf --timeout=180s

echo ""
echo "Esperando health en 127.0.0.1:${INGRESS_PORT} (hasta 60s)..."
deadline=$((SECONDS + 60))
health_ok=false
while [ "$SECONDS" -lt "$deadline" ]; do
  if curl -4 -fsS --connect-timeout 3 "http://127.0.0.1:${INGRESS_PORT}/health" -H "Host: app.localtest.me" >/dev/null; then
    health_ok=true
    break
  fi
  sleep 2
done
if [[ "$health_ok" != true ]]; then
  echo "ERROR: la app no respondió en 127.0.0.1:${INGRESS_PORT} tras 60s. Ejecutá: make diagnose" >&2
  exit 1
fi
echo "Health OK."

echo ""
echo "Cluster listo. En ESTA y en nuevas terminales usá:"
echo "  export KUBECONFIG=\"${HOME}/.kube/kind-${CLUSTER_NAME}\""
echo ""
echo "Probar la app (esperá ~30s si el ingress acaba de crear):"
echo "  curl -fsS \"http://127.0.0.1:${INGRESS_PORT}/health\" -H \"Host: app.localtest.me\""
echo "  # o: curl -4 -fsS \"http://app.localtest.me:${INGRESS_PORT}/health\""
echo ""
echo "Solo si el curl anterior responde OK: make load"
echo "kubectl -n monitoring port-forward svc/kps-grafana 3001:80  # admin + TF_VAR_grafana_admin_password"