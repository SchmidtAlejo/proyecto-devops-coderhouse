variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "worker_nodes" {
  type = number
}

variable "ingress_http_host_port" {
  type = number
}

variable "ingress_https_host_port" {
  type = number
}