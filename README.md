# Proyecto Final DevOps — Pipeline CI/CD completo

API en Node.js/Express empaquetada con Docker, infraestructura en Terraform (cluster **kind** + plataforma Kubernetes), despliegue con manifiestos y Kustomize, monitoreo con Prometheus/Grafana, seguridad SAST/DAST en GitHub Actions y prácticas **FinOps**.

## Arquitectura

```mermaid
flowchart TB
  dev[Desarrollador] -->|git push| gh[GitHub Actions]
  gh --> test[Tests y lint]
  gh --> sast[SAST CodeQL y npm audit]
  gh --> trivy[Trivy IaC e imagen]
  gh --> ghcr[Push imagen GHCR]
  gh --> tf[Terraform kind]
  tf --> k8s[Ingress metrics Prometheus]
  gh --> deploy[kubectl apply HPA]
  deploy --> zap[OWASP ZAP DAST]
  zap --> destroy[Terraform destroy FinOps]
```

## Requisitos

| Herramienta | Uso |
|-------------|-----|
| Node.js 20+ | Desarrollo y tests |
| Docker | Imágenes y kind |
| kind, kubectl, kustomize | Cluster local |
| Terraform >= 1.5 | Infraestructura |
| Helm 3 | Charts instalados por Terraform |

Instalación sugerida (macOS):

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform kind helm kustomize kubectl
```

## Ejecución local — solo aplicación

```bash
cd app
npm ci
npm test
npm start
# http://localhost:3000/health
```

## Ejecución local — compose con monitoreo

```bash
docker compose up --build
# API:        http://localhost:3000
# Prometheus: http://localhost:9090
# Grafana:    http://localhost:3001 (admin / admin)
```

## Entorno de pruebas — Kubernetes (kind + Terraform)

```bash
export TF_VAR_grafana_admin_password="tu-password-seguro"
make up
```

- App vía Ingress: **http://app.localtest.me:8080/**
- Validar:

```bash
curl http://app.localtest.me:8080/health
kubectl get pods,svc,ingress,hpa -n devops-pf
```

Probar auto-escalado:

```bash
make load
kubectl get hpa -n devops-pf -w
```

Grafana en el cluster (cuando el stack termina de instalar):

```bash
kubectl port-forward -n monitoring svc/kps-grafana 3001:80
# usuario admin, password: valor de TF_VAR_grafana_admin_password
```

Apagar infraestructura:

```bash
make down
```

## Pipeline CI/CD (GitHub Actions)

| Workflow | Disparador | Qué hace |
|----------|------------|----------|
| [ci-cd.yml](.github/workflows/ci-cd.yml) | push/PR `main` | lint, tests, npm audit, Trivy config |
| | push `main` | build, Trivy imagen, push GHCR, Terraform apply, deploy, smoke, carga HPA, ZAP, artefactos, `terraform destroy` |
| | PR | build de imagen sin push |
| [codeql.yml](.github/workflows/codeql.yml) | push/PR/schedule | SAST CodeQL |
| [pr-terraform.yml](.github/workflows/pr-terraform.yml) | PR en `terraform/` | fmt, validate, plan |

Secretos opcionales en GitHub: `GRAFANA_ADMIN_PASSWORD` (si no se define, Terraform usa el default documentado en `terraform.tfvars.example`).

## Seguridad

- **SAST:** ESLint, CodeQL, `npm audit --audit-level=high`
- **Contenedores / IaC:** Trivy (imagen + Terraform/K8s), reportes SARIF en Security
- **DAST:** OWASP ZAP baseline contra el Ingress desplegado en CI
- Sin credenciales en el repositorio; `.gitignore` excluye `terraform.tfvars` con secretos reales

Detalle: [docs/seguridad.md](docs/seguridad.md)

## FinOps

- HPA (1–5 réplicas, CPU 50%)
- `ResourceQuota` y `LimitRange` en namespace (Terraform)
- CronJobs de apagado/encendido (**suspendidos por defecto**; activar cuando quieras usarlos en un entorno largo)
- Cluster de CI efímero con `terraform destroy` al final del job
- Imagen multi-stage Alpine y Prometheus con retención de 2 días

Detalle: [docs/finops.md](docs/finops.md)

## Validación y evidencias

1. Captura de workflow en verde en GitHub Actions.
2. `kubectl get hpa` mostrando escalado tras `make load`.
3. Dashboard en Grafana (local compose o port-forward).
4. Artefactos `coverage` y `deploy-evidence` del workflow.

Plantilla de capturas: [docs/evidencias/README.md](docs/evidencias/README.md)

## Informe de entrega

Documento base para **PF+SCHMIDT.pdf**: [docs/PFSCHMIDT.md](docs/PFSCHMIDT.md)

## Estructura del repositorio

```
app/              # API Node.js
terraform/        # kind + Helm (ingress, metrics-server, kube-prometheus-stack)
k8s/              # Manifiestos Kustomize + HPA + monitoreo + FinOps
monitoring/local/ # Prometheus/Grafana para docker compose
.github/workflows/
scripts/          # local-up, local-down, load-test
docs/             # Informe y evidencias
```

## Commits sugeridos

Ver [COMMIT_GUIDE.md](COMMIT_GUIDE.md) para la secuencia de commits alineada a la entrega.