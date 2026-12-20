# DevSecOps

## Controles en el pipeline

| Capa | Herramienta | Momento |
|------|-------------|---------|
| SAST estático | ESLint | cada CI |
| SAST profundo | GitHub CodeQL | push/PR y semanal |
| Dependencias | npm audit (--audit-level=high) | cada CI |
| IaC / manifiestos | Trivy config (SARIF) | cada CI |
| Imagen | Trivy image (SARIF) | push a main |
| DAST | OWASP ZAP baseline | tras deploy en CI |

## Buenas prácticas aplicadas

- Contenedor sin root, filesystem de solo lectura con `emptyDir` para `/tmp`.
- `capabilities.drop: ALL` en el Deployment.
- Secretos vía `GITHUB_TOKEN` / GitHub Secrets, nunca en git.
- `.gitignore` para `terraform.tfvars` con passwords reales.

## Cómo revisar resultados

- Pestaña **Security** del repositorio: alertas CodeQL y SARIF de Trivy.
- Logs del job `build-deploy` en Actions: paso OWASP ZAP.