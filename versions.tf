terraform {
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.27"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
    grafana = {
      source  = "grafana/grafana"
      version = "~> 5.2"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.6"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3"
    }
  }
}
