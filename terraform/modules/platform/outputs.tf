output "monitoring_namespace" {
  value = var.install_monitoring_stack ? "monitoring" : ""
}