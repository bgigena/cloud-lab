terraform {
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "2.9.0"
    }
  }
}

provider "kind" {}

resource "kind_cluster" "devops_lab" {
  name            = "braian-devops-cluster"
  node_image      = "kindest/node:v1.27.3"
  wait_for_ready  = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"
    }

    node {
      role = "worker"
    }
  }
}

provider "helm" {
  kubernetes {
    host                   = kind_cluster.devops_lab.endpoint
    client_certificate     = kind_cluster.devops_lab.client_certificate
    client_key             = kind_cluster.devops_lab.client_key
    cluster_ca_certificate = kind_cluster.devops_lab.cluster_ca_certificate
  }
}

resource "helm_release" "grafana" {
  name             = "grafana"
  repository       = "https://grafana.github.io/helm-charts"
  chart            = "grafana"
  namespace        = "monitoring"
  create_namespace = true

  depends_on = [kind_cluster.devops_lab]

  set {
    name  = "adminPassword"
    value = var.grafana_admin_password
  }
}

output "kubeconfig" {
  value     = kind_cluster.devops_lab.kubeconfig
  sensitive = true
}