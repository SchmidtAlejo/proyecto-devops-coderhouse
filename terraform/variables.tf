variable "cluster_name" {
  description = "Nombre del cluster kind"
  type        = string
  default     = "devops-pf"
}

variable "kubernetes_version" {
  description = "Imagen de nodo kind (tag kindest/node)"
  type        = string
  default     = "v1.31.2"
}

variable "worker_nodes" {
  description = "Cantidad de nodos worker"
  type        = number
  default     = 1
}

variable "ingress_http_host_port" {
  description = "Puerto en el host para HTTP del ingress (evita privilegios en macOS usando 8080)"
  type        = number
  default     = 8080
}

variable "ingress_https_host_port" {
  description = "Puerto en el host para HTTPS del ingress"
  type        = number
  default     = 8443
}

variable "app_namespace" {
  description = "Namespace de la aplicación"
  type        = string
  default     = "devops-pf"
}

variable "grafana_admin_password" {
  description = "Contraseña admin de Grafana (no commitear valores reales)"
  type        = string
  sensitive   = true
  default     = "changeme-grafana"
}

variable "install_monitoring_stack" {
  description = "Instalar kube-prometheus-stack via Helm"
  type        = bool
  default     = true
}