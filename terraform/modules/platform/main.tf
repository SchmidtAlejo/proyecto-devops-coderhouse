resource "kubernetes_namespace" "app" {
  metadata {
    name = var.app_namespace
    labels = {
      "app.kubernetes.io/part-of" = "devops-pf"
    }
  }
}

resource "kubernetes_resource_quota" "app" {
  metadata {
    name      = "devops-pf-quota"
    namespace = kubernetes_namespace.app.metadata[0].name
  }

  spec {
    hard = {
      "pods"            = "20"
      "requests.cpu"    = "4"
      "requests.memory" = "4Gi"
      "limits.cpu"      = "8"
      "limits.memory"   = "8Gi"
    }
  }
}

resource "kubernetes_limit_range" "app" {
  metadata {
    name      = "devops-pf-limits"
    namespace = kubernetes_namespace.app.metadata[0].name
  }

  spec {
    limit {
      type = "Container"
      default_request = {
        cpu    = "50m"
        memory = "64Mi"
      }
      default = {
        cpu    = "500m"
        memory = "256Mi"
      }
    }
  }
}

resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  namespace        = "ingress-nginx"
  create_namespace = true
  version          = "4.11.3"

  set {
    name  = "controller.ingressClassResource.default"
    value = "true"
  }

  set {
    name  = "controller.watchIngressWithoutClass"
    value = "true"
  }

  set {
    name  = "controller.resources.requests.cpu"
    value = "50m"
  }

  set {
    name  = "controller.resources.requests.memory"
    value = "90Mi"
  }
}

resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  namespace  = "kube-system"
  version    = "3.12.2"
  wait       = true

  values = [file("${path.module}/values/metrics-server.yaml")]

  depends_on = [helm_release.ingress_nginx]
}

locals {
  kube_prometheus_values = templatefile("${path.module}/values/kube-prometheus-stack.yaml", {
    grafana_admin_password = var.grafana_admin_password
  })
}

resource "helm_release" "kube_prometheus_stack" {
  count            = var.install_monitoring_stack ? 1 : 0
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true
  version          = "67.5.0"
  timeout          = 600

  values = [local.kube_prometheus_values]

  depends_on = [helm_release.metrics_server]
}