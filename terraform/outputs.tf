output "cluster_name" {
  value       = module.kind_cluster.cluster_name
  description = "Nombre del cluster kind"
}

output "kubeconfig_path" {
  value       = module.kind_cluster.kubeconfig_path
  description = "Ruta al kubeconfig generado por el provider kind"
  sensitive   = true
}

output "ingress_http_url" {
  value       = "http://app.localtest.me:${var.ingress_http_host_port}"
  description = "URL base para acceder a la app via Ingress"
}

output "grafana_namespace" {
  value       = module.platform.monitoring_namespace
  description = "Namespace del stack de monitoreo"
}