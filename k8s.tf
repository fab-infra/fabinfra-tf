# Local storage class
resource "kubernetes_storage_class_v1" "k8s_local_storage" {
  metadata {
    name = "local-storage"
  }
  storage_provisioner = "kubernetes.io/no-provisioner"
  volume_binding_mode = "WaitForFirstConsumer"
}

# Extra namespaces
resource "kubernetes_namespace_v1" "k8s_extra_ns" {
  for_each = toset(var.k8s_namespaces)

  metadata {
    name = each.value
    labels = {
      "name" = each.value
    }
  }
}

# Gateway cluster roles
resource "kubernetes_cluster_role_v1" "k8s_gateway_httproute_view" {
  metadata {
    name = "gateway-httproute-view"
    labels = {
      "rbac.authorization.k8s.io/aggregate-to-view"  = "true"
      "rbac.authorization.k8s.io/aggregate-to-edit"  = "true"
      "rbac.authorization.k8s.io/aggregate-to-admin" = "true"
    }
  }
  rule {
    api_groups = ["gateway.networking.k8s.io"]
    resources  = ["httproutes"]
    verbs      = ["get", "list", "watch"]
  }
}
resource "kubernetes_cluster_role_v1" "k8s_gateway_httproute_edit" {
  metadata {
    name = "gateway-httproute-edit"
    labels = {
      "rbac.authorization.k8s.io/aggregate-to-edit"  = "true"
      "rbac.authorization.k8s.io/aggregate-to-admin" = "true"
    }
  }
  rule {
    api_groups = ["gateway.networking.k8s.io"]
    resources  = ["httproutes"]
    verbs      = ["create", "update", "patch", "delete", "deletecollection"]
  }
}

# Agentgateway
resource "kubernetes_namespace_v1" "k8s_agentgateway_ns" {
  metadata {
    name = "agentgateway-system"
    labels = {
      "name" = "agentgateway-system"
    }
  }
}
resource "helm_release" "k8s_agentgateway_crds" {
  name       = "agentgateway-crds"
  repository = "oci://cr.agentgateway.dev/charts"
  chart      = "agentgateway-crds"
  version    = var.k8s_agentgateway_version
  namespace  = kubernetes_namespace_v1.k8s_agentgateway_ns.metadata[0].name
}
resource "helm_release" "k8s_agentgateway" {
  name       = "agentgateway"
  repository = "oci://cr.agentgateway.dev/charts"
  chart      = "agentgateway"
  version    = var.k8s_agentgateway_version
  namespace  = kubernetes_namespace_v1.k8s_agentgateway_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/agentgateway.values.yaml")]

  depends_on = [helm_release.k8s_agentgateway_crds]
}
resource "helm_release" "k8s_agentgateway_config" {
  name      = "agentgateway-config"
  chart     = "${path.module}/k8s/charts/agentgateway-config"
  namespace = kubernetes_namespace_v1.k8s_agentgateway_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/agentgateway-config.values.yaml")]

  set_list = [
    {
      name  = "gateway[0].parameters.service.spec.externalIPs"
      value = var.k8s_agentgateway_external_ips
    }
  ]

  depends_on = [helm_release.k8s_agentgateway]
}

# Calico Tigera operator
resource "kubernetes_namespace_v1" "k8s_calico_ns" {
  metadata {
    name = "tigera-operator"
    labels = {
      "name" = "tigera-operator"
    }
  }
}
resource "helm_release" "k8s_calico" {
  name       = "calico"
  repository = "https://docs.projectcalico.org/charts"
  chart      = "tigera-operator"
  version    = var.k8s_calico_version
  namespace  = "tigera-operator"

  values = [file("${path.module}/k8s/values/calico.values.yaml")]
}

# Cert-manager
resource "kubernetes_namespace_v1" "k8s_certmanager_ns" {
  metadata {
    name = "cert-manager"
    labels = {
      "name" = "cert-manager"
    }
  }
}
resource "helm_release" "k8s_certmanager" {
  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  version    = var.k8s_certmanager_version
  namespace  = kubernetes_namespace_v1.k8s_certmanager_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/cert-manager.values.yaml")]
}

# Cert-manager configuratrion
resource "helm_release" "k8s_certmanager_config" {
  name      = "cert-manager-config"
  chart     = "${path.module}/k8s/charts/cert-manager-config"
  namespace = kubernetes_namespace_v1.k8s_certmanager_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/cert-manager-config.values.yaml")]

  set_sensitive = [
    {
      name  = "clusterIssuer.ca.root.crt"
      value = var.k8s_certmanager_root_ca_crt
    },
    {
      name  = "clusterIssuer.ca.root.key"
      value = var.k8s_certmanager_root_ca_key
    }
  ]
}

# Cert-manager webhook for OVH
resource "helm_release" "k8s_certmanager_webhook_ovh" {
  name       = "cert-manager-webhook-ovh"
  repository = "https://aureq.github.io/cert-manager-webhook-ovh/"
  chart      = "cert-manager-webhook-ovh"
  version    = var.k8s_certmanager_webhook_ovh_version
  namespace  = kubernetes_namespace_v1.k8s_certmanager_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/cert-manager-webhook-ovh.values.yaml")]

  set_sensitive = [
    {
      name  = "issuers[0].ovhAuthentication.applicationKey"
      value = var.k8s_certmanager_webhook_ovh_application_key
    },
    {
      name  = "issuers[0].ovhAuthentication.applicationSecret"
      value = var.k8s_certmanager_webhook_ovh_application_secret
    },
    {
      name  = "issuers[0].ovhAuthentication.applicationConsumerKey"
      value = var.k8s_certmanager_webhook_ovh_consumer_key
    }
  ]
}

# Elastic ECK operator
resource "kubernetes_namespace_v1" "k8s_elastic_operator_ns" {
  metadata {
    name = "elastic-system"
    labels = {
      "name" = "elastic-system"
    }
  }
}
resource "helm_release" "k8s_elastic_operator" {
  name       = "elastic-operator"
  repository = "https://helm.elastic.co"
  chart      = "eck-operator"
  version    = var.k8s_elastic_operator_version
  namespace  = kubernetes_namespace_v1.k8s_elastic_operator_ns.metadata[0].name
}

# Ingress Nginx
resource "kubernetes_namespace_v1" "k8s_ingress_nginx_ns" {
  metadata {
    name = "ingress-nginx"
    labels = {
      "name" = "ingress-nginx"
    }
  }
}
resource "helm_release" "k8s_ingress_nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx/"
  chart      = "ingress-nginx"
  version    = var.k8s_ingress_nginx_version
  namespace  = kubernetes_namespace_v1.k8s_ingress_nginx_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/ingress-nginx.values.yaml")]

  set = [
    {
      name  = "controller.service.externalIPs"
      value = "{${join(",", var.k8s_ingress_nginx_external_ips)}}"
    }
  ]
}

# Kubelet CSR Approver
resource "helm_release" "k8s_kubelet_csr_approver" {
  name       = "kubelet-csr-approver"
  repository = "https://postfinance.github.io/kubelet-csr-approver/"
  chart      = "kubelet-csr-approver"
  version    = var.k8s_kubelet_csr_approver_version
  namespace  = "kube-system"
}

# Metrics Server
resource "helm_release" "k8s_metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = var.k8s_metrics_server_version
  namespace  = "kube-system"
}

# OpenEBS
resource "kubernetes_namespace_v1" "k8s_openebs_ns" {
  metadata {
    name = "openebs"
    labels = {
      "name" = "openebs"
    }
  }
}
resource "helm_release" "k8s_openebs" {
  name       = "openebs"
  repository = "https://openebs.github.io/openebs"
  chart      = "openebs"
  version    = var.k8s_openebs_version
  namespace  = kubernetes_namespace_v1.k8s_openebs_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/openebs.values.yaml")]
}

# Velero
resource "kubernetes_namespace_v1" "k8s_velero_ns" {
  metadata {
    name = "velero"
    labels = {
      "name" = "velero"
    }
  }
}
resource "helm_release" "k8s_velero" {
  name       = "velero"
  repository = "https://vmware-tanzu.github.io/helm-charts"
  chart      = "velero"
  version    = var.k8s_velero_version
  namespace  = kubernetes_namespace_v1.k8s_velero_ns.metadata[0].name

  values = [file("${path.module}/k8s/values/velero.values.yaml")]

  set_sensitive = [
    {
      name  = "credentials.secretContents.cloud"
      value = "[default]\naws_access_key_id=${var.k8s_velero_s3_access_key_id}\naws_secret_access_key=${var.k8s_velero_s3_secret_access_key}\n"
    }
  ]
}
