# Guía de commits (vos ejecutás git)

Desde la raíz del proyecto:

```bash
git init
git branch -M main
```

Luego, en orden:

## 1. `chore: estructura inicial del repo, .gitignore y .editorconfig`

```bash
git add .gitignore .editorconfig
git commit -m "chore: estructura inicial del repo, .gitignore y .editorconfig"
```

## 2. `feat(app): API Express con health, readiness y metricas Prometheus`

```bash
git add app/package.json app/package-lock.json app/.eslintrc.json app/src/
git commit -m "feat(app): API Express con health, readiness y metricas Prometheus"
```

## 3. `test(app): tests unitarios con Jest y Supertest`

```bash
git add app/tests/
git commit -m "test(app): tests unitarios con Jest y Supertest"
```

## 4. `build(docker): Dockerfile multi-stage no-root y .dockerignore`

```bash
git add app/Dockerfile app/.dockerignore
git commit -m "build(docker): Dockerfile multi-stage no-root y .dockerignore"
```

## 5. `feat(monitoring): docker-compose local con Prometheus y Grafana`

```bash
git add docker-compose.yml monitoring/
git commit -m "feat(monitoring): docker-compose local con Prometheus y Grafana"
```

## 6. `feat(terraform): modulo kind-cluster con ingress-ready`

```bash
git add terraform/versions.tf terraform/variables.tf terraform/main.tf terraform/outputs.tf \
  terraform/terraform.tfvars.example terraform/envs/ terraform/modules/kind-cluster/
git commit -m "feat(terraform): modulo kind-cluster con ingress-ready"
```

## 7. `feat(terraform): modulo platform con ingress-nginx, metrics-server y kube-prometheus-stack`

```bash
git add terraform/modules/platform/ terraform/.terraform.lock.hcl
git commit -m "feat(terraform): modulo platform con ingress-nginx, metrics-server y kube-prometheus-stack"
```

## 8. `feat(k8s): Deployment, Service e Ingress con Kustomize`

```bash
git add k8s/kustomization.yaml k8s/deployment.yaml k8s/service.yaml k8s/ingress.yaml
git commit -m "feat(k8s): Deployment, Service e Ingress con Kustomize"
```

## 9. `feat(k8s): HPA y PodDisruptionBudget`

```bash
git add k8s/hpa.yaml k8s/pdb.yaml
git commit -m "feat(k8s): HPA y PodDisruptionBudget"
```

## 10. `feat(monitoring): ServiceMonitor, PrometheusRule y dashboard de Grafana`

```bash
git add k8s/servicemonitor.yaml k8s/prometheusrule.yaml k8s/grafana-dashboard-configmap.yaml
git commit -m "feat(monitoring): ServiceMonitor, PrometheusRule y dashboard de Grafana"
```

## 11. `feat(finops): ResourceQuota, LimitRange y CronJobs de apagado fuera de horario`

```bash
git add k8s/finops-cronjobs.yaml
git commit -m "feat(finops): CronJobs de apagado fuera de horario y documentacion FinOps"
```

_(ResourceQuota y LimitRange ya están en el módulo platform del commit 7.)_

## 12. `ci: pipeline build, test, SAST, push a GHCR, deploy en kind, DAST y destroy`

```bash
git add .github/workflows/ci-cd.yml
git commit -m "ci: pipeline build, test, SAST, push a GHCR, deploy en kind, DAST y destroy"
```

## 13. `ci: CodeQL, terraform plan en PR y Dependabot`

```bash
git add .github/workflows/codeql.yml .github/workflows/pr-terraform.yml .github/dependabot.yml
git commit -m "ci: CodeQL, terraform plan en PR y Dependabot"
```

## 14. `chore(scripts): scripts local-up, load-test, local-down y Makefile`

```bash
git add scripts/ Makefile
git commit -m "chore(scripts): scripts local-up, load-test, local-down y Makefile"
```

## 15. `docs: README con ejecucion local, entorno de pruebas y validacion`

```bash
git add README.md docs/arquitectura.md docs/seguridad.md docs/finops.md COMMIT_GUIDE.md
git commit -m "docs: README con ejecucion local, entorno de pruebas y validacion"
```

## 16. `docs: evidencias e informe PFSCHMIDT`

Después de agregar tus screenshots en `docs/evidencias/`:

```bash
git add docs/PFSCHMIDT.md docs/evidencias/
git commit -m "docs: evidencias e informe PFSCHMIDT"
```

## Publicar en GitHub

```bash
gh repo create devops-pf-schmidt --public --source=. --remote=origin
git push -u origin main
```

Ajustá el nombre del repo si querés otro. Opcional: secret `GRAFANA_ADMIN_PASSWORD` en Settings → Secrets.