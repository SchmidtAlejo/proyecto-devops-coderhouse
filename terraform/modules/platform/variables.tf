variable "app_namespace" {
  type = string
}

variable "grafana_admin_password" {
  type      = string
  sensitive = true
}

variable "install_monitoring_stack" {
  type = bool
}