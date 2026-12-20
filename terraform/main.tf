provider "kind" {}

module "kind_cluster" {
  source = "./modules/kind-cluster"

  cluster_name            = var.cluster_name
  kubernetes_version      = var.kubernetes_version
  worker_nodes            = var.worker_nodes
  ingress_http_host_port  = var.ingress_http_host_port
  ingress_https_host_port = var.ingress_https_host_port
}

provider "kubernetes" {
  host                   = module.kind_cluster.endpoint
  cluster_ca_certificate = module.kind_cluster.cluster_ca_certificate
  client_certificate     = module.kind_cluster.client_certificate
  client_key             = module.kind_cluster.client_key
}

provider "helm" {
  kubernetes {
    host                   = module.kind_cluster.endpoint
    cluster_ca_certificate = module.kind_cluster.cluster_ca_certificate
    client_certificate     = module.kind_cluster.client_certificate
    client_key             = module.kind_cluster.client_key
  }
}

module "platform" {
  source = "./modules/platform"

  app_namespace            = var.app_namespace
  grafana_admin_password   = var.grafana_admin_password
  install_monitoring_stack = var.install_monitoring_stack
}