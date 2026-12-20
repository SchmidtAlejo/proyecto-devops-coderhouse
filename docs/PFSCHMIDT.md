# Informe Proyecto Final DevOps — Schmidt

**Formato de entrega:** exportar este documento a `PFSCHMIDT.pdf` e incluir las capturas de `docs/evidencias/`.

---

## 1. Resumen ejecutivo

Se implementó un pipeline CI/CD de punta a punta para una API Node.js: construcción y prueba automatizadas, análisis de seguridad (SAST/DAST), infraestructura como código con Terraform sobre un cluster Kubernetes (kind), despliegue con Ingress y HPA, monitoreo con Prometheus y Grafana, y medidas FinOps (cuotas, escalado y destrucción del entorno de CI).

**Repositorio:** _(completar URL de GitHub tras crear el repo)_

---

## 2. Aplicación

- Stack: Node.js 20, Express, `prom-client`.
- Endpoints: `/`, `/health`, `/ready`, `/api/items`, `/metrics`.
- Tests: Jest + Supertest con cobertura en `app/coverage/`.

---

## 3. Docker

- Dockerfile multi-stage en `app/Dockerfile`: etapas `deps`, `test` (lint + tests) y `runtime` (Alpine, usuario `nodejs`, healthcheck HTTP).
- Registry: GitHub Container Registry (`ghcr.io/<owner>/<repo>`).

---

## 4. Terraform

- Raíz: `terraform/` con variables por entorno (`envs/dev.tfvars`, `envs/ci.tfvars`).
- Módulo **kind-cluster**: cluster con label `ingress-ready` y mapeo de puertos 8080/8443.
- Módulo **platform**: ingress-nginx, metrics-server, kube-prometheus-stack, namespace `devops-pf` con ResourceQuota y LimitRange.
- Backend remoto S3 documentado como opción en `versions.tf` (no obligatorio en kind local).

---

## 5. Kubernetes

Manifiestos en `k8s/` (Kustomize):

| Recurso | Función |
|---------|---------|
| Deployment | 2 réplicas, probes, securityContext endurecido |
| Service | ClusterIP puerto 80 |
| Ingress | Host `app.localtest.me`, clase nginx |
| HPA | CPU 50%, 1–5 réplicas |
| PDB | minAvailable 1 |
| ServiceMonitor / PrometheusRule | Métricas y alertas |
| ConfigMap dashboard | Grafana sidecar |
| CronJobs FinOps | Apagado/encendido (suspendidos por defecto) |

---

## 6. Pipeline CI/CD

Archivo principal: `.github/workflows/ci-cd.yml`

**Etapas:** lint/test → npm audit + Trivy config (paralelo) → build/push imagen → Trivy imagen → Terraform apply → deploy → smoke → carga HPA → ZAP → artefactos → Terraform destroy.

Workflows adicionales: CodeQL (`codeql.yml`), plan Terraform en PR (`pr-terraform.yml`), Dependabot.

---

## 7. Monitoreo

- **Local:** `docker compose` con Prometheus (`:9090`) y Grafana (`:3001`).
- **Cluster:** kube-prometheus-stack; dashboard `DevOps PF API` vía ConfigMap; reglas de alerta por error rate y réplicas.

---

## 8. Seguridad (DevSecOps)

CodeQL, npm audit, Trivy (config + imagen), OWASP ZAP baseline post-deploy. Resultados SARIF en GitHub Security.

---

## 9. FinOps

HPA, requests/limits bajos, cuotas de namespace, retención corta en Prometheus, destrucción automática del cluster en CI, CronJobs de apagado documentados.

---

## 10. Cómo reproducir

Ver [README.md](../README.md):

```bash
cd app && npm ci && npm test
make up
curl http://app.localtest.me:8080/health
make load
make down
```

---

## 11. Evidencias

Insertar capturas de `docs/evidencias/` y enlace al run de GitHub Actions exitoso.

---

## 12. Conclusión

El repositorio permite a otro desarrollador clonar, ejecutar tests locales, levantar el stack en kind y validar el pipeline en GitHub sin asistencia adicional, cumpliendo los criterios de la rúbrica (pipeline, IaC/K8s, monitoreo/seguridad/FinOps).