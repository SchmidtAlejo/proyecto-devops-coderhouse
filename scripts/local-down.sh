#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TFVARS="${TFVARS:-envs/dev.tfvars}"

cd "$ROOT/terraform"
terraform destroy -auto-approve -input=false -var-file="$TFVARS"