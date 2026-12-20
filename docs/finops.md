# FinOps y optimización de costos

Este proyecto usa **kind** (sin costo de cloud). Las mismas prácticas aplican en EKS/AKS/GKE.

## Medidas implementadas

1. **Auto-escalado (HPA)** — Escala entre 1 y 5 réplicas según CPU (~50%), evitando sobre-provisionar réplicas fijas.
2. **Requests y limits** — Deployment con `cpu: 50m`, `memory: 64Mi` requests; límites acotados.
3. **Cuotas de namespace** — `ResourceQuota` y `LimitRange` creados por Terraform limitan consumo agregado.
4. **Monitoreo liviano** — Prometheus con retención de 2 días; node-exporter deshabilitado en values de Helm.
5. **Cluster efímero en CI** — `terraform destroy` al final del job en GitHub Actions (siempre, incluso si falla un paso intermedio).
6. **CronJobs de apagado** — `finops-scale-down` / `finops-scale-up` en horario laboral Argentina (`suspend: true` por defecto para no interrumpir demos; documentar `kubectl patch cronjob ... -p '{"spec":{"suspend":false}}'` al activarlos).

## Cómo evidenciar

- Log del paso **Terraform destroy** en Actions.
- `kubectl describe resourcequota -n devops-pf` tras `make up`.
- Captura de HPA con `kubectl get hpa` antes y después de `make load`.