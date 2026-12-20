#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLUSTER_NAME="${CLUSTER_NAME:-devops-pf-dev}"
IMAGE="${IMAGE:-devops-pf-api:local}"
TFVARS="${TFVARS:-envs/dev.tfvars}"
INGRESS_PORT="${INGRESS_PORT:-8080}"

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

echo "App: http://app.localtest.me:${INGRESS_PORT}/"
echo "kubectl -n monitoring port-forward svc/kps-grafana 3001:80  # admin / (password en TF_VAR_grafana_admin_password)"