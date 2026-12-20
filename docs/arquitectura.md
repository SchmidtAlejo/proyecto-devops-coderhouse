# Arquitectura

## Componentes

1. **Aplicación (`app/`)** — API REST Express con endpoints de salud y métricas Prometheus (`prom-client`).
2. **Contenedor** — Dockerfile multi-stage: etapa `test` (lint + Jest), etapa `runtime` con usuario no-root.
3. **Infraestructura (`terraform/`)**
   - Módulo `kind-cluster`: cluster Kubernetes local con puertos 8080/8443 mapeados al ingress.
   - Módulo `platform`: ingress-nginx, metrics-server (métricas para HPA), kube-prometheus-stack, namespace de la app con cuotas.
4. **Carga de trabajo (`k8s/`)** — Deployment, Service, Ingress (`app.localtest.me`), HPA, PDB, ServiceMonitor, reglas de alerta y dashboard de Grafana.
5. **CI/CD** — GitHub Actions: calidad, seguridad, publicación en GHCR, aprovisionamiento, despliegue, pruebas dinámicas y destrucción del cluster.

## Flujo de despliegue en CI

1. Commit en `main` dispara el workflow.
2. Jobs paralelos: tests, `npm audit`, Trivy config.
3. Build y push de imagen a `ghcr.io/<owner>/<repo>:<sha>`.
4. `terraform apply -var-file=envs/ci.tfvars` crea kind e instala la plataforma.
5. `kind load docker-image` + `kubectl apply -k k8s/`.
6. Smoke test HTTP, carga para HPA, ZAP baseline.
7. `terraform destroy` libera recursos (FinOps).

## Red y acceso

- Tráfico externo al host `app.localtest.me` (resuelve a 127.0.0.1) puerto **8080** → nodo kind → ingress-nginx → Service → Pods.