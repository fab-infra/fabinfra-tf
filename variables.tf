# State encryption
variable "encryption_passphrase" {
  description = "Passphrase for state encryption"
  sensitive   = true
}

# OVH provider
variable "ovh_endpoint" {
  description = "OVH API endpoint"
}
variable "ovh_application_key" {
  description = "OVH application key"
  sensitive   = true
}
variable "ovh_application_secret" {
  description = "OVH application secret"
  sensitive   = true
}
variable "ovh_consumer_key" {
  description = "OVH consumer key"
  sensitive   = true
}
variable "ovh_project_id" {
  description = "OVH public cloud project ID"
}
variable "ovh_region" {
  description = "OVH public cloud region"
}

# Google Cloud provider
variable "gcp_project_id" {
  description = "GCP project ID"
}
variable "gcp_region" {
  description = "GCP region"
}
variable "gcp_billing_notification_email" {
  description = "GCP billing notification email address"
}

# Grafana provider
variable "grafana_url" {
  description = "Grafana URL"
}
variable "grafana_auth" {
  description = "Grafana API key"
  sensitive   = true
}
variable "grafana_sm_url" {
  description = "Grafana Synthetic Monitoring URL"
}
variable "grafana_sm_access_token" {
  description = "Grafana Synthetic Monitoring access token"
  sensitive   = true
}

# Kubernetes provider
variable "k8s_host" {
  description = "Kubernetes master host name"
}
variable "k8s_ca_cert" {
  description = "Kubernetes cluster CA certificate (base64-encoded PEM)"
}
variable "k8s_token" {
  description = "Kubernetes service account token"
  sensitive   = true
}

# Kubernetes config
variable "k8s_agentgateway_version" {
  description = "Agentgateway Helm chart version"
}
variable "k8s_agentgateway_external_ips" {
  type        = list(string)
  description = "Agentgateway external IPs list"
}
variable "k8s_calico_version" {
  description = "Calico Helm chart version"
}
variable "k8s_certmanager_version" {
  description = "Cert-manager Helm chart version"
}
variable "k8s_certmanager_root_ca_crt" {
  description = "Root CA certificate (PEM-encoded)"
  sensitive   = true
}
variable "k8s_certmanager_root_ca_key" {
  description = "Root CA key (PEM-encoded)"
  sensitive   = true
}
variable "k8s_certmanager_webhook_ovh_version" {
  description = "Cert-manager Webhook OVH Helm chart version"
}
variable "k8s_certmanager_webhook_ovh_application_key" {
  description = "Cert-manager Webhook OVH application key"
  sensitive   = true
}
variable "k8s_certmanager_webhook_ovh_application_secret" {
  description = "Cert-manager Webhook OVH application secret"
  sensitive   = true
}
variable "k8s_certmanager_webhook_ovh_consumer_key" {
  description = "Cert-manager Webhook OVH consumer key"
  sensitive   = true
}
variable "k8s_elastic_operator_version" {
  description = "Elastic ECK operator Helm chart version"
}
variable "k8s_ingress_nginx_version" {
  description = "Ingress Nginx Helm chart version"
}
variable "k8s_ingress_nginx_external_ips" {
  type        = list(string)
  description = "Ingress Nginx external IPs list"
}
variable "k8s_kubelet_csr_approver_version" {
  description = "Kubelet CSR Approver chart version"
}
variable "k8s_metrics_server_version" {
  description = "Metrics Server chart version"
}
variable "k8s_namespaces" {
  default     = []
  type        = list(string)
  description = "Extra Kubernetes namespaces to create"
}
variable "k8s_openebs_version" {
  description = "OpenEBS chart version"
}
variable "k8s_velero_version" {
  description = "Velero Helm chart version"
}
variable "k8s_velero_s3_access_key_id" {
  description = "Velero S3 Access Key ID"
  sensitive   = true
}
variable "k8s_velero_s3_secret_access_key" {
  description = "Velero S3 Secret Access Key"
  sensitive   = true
}

# DNS config
variable "dns_zone" {
  description = "DNS zone name"
}
variable "dns_records" {
  default = []
  type = list(object({
    name   = string
    ttl    = number
    type   = string
    target = string
  }))
  description = "DNS records"
}

# Infra
variable "infra_namespace" {
  description = "Infra Kubernetes namespace"
}
variable "infra_backups_gcs_sa" {
  description = "Google Service Account JSON key for backups"
  sensitive   = true
}
variable "infra_backups_s3_access_key_id" {
  description = "Amazon S3 Access Key ID for backups"
  sensitive   = true
}
variable "infra_backups_s3_secret_access_key" {
  description = "Amazon S3 Secret Access Key for backups"
  sensitive   = true
}
variable "infra_otelcol_mysql_monitoring_username" {
  description = "OpenTelemetry MySQL monitoring username"
}
variable "infra_otelcol_mysql_monitoring_password" {
  description = "OpenTelemetry MySQL monitoring password"
  sensitive   = true
}
variable "infra_otelcol_otlphttp_endpoint" {
  description = "OpenTelemetry OTLP HTTP endpoint"
}
variable "infra_otelcol_otlphttp_username" {
  description = "OpenTelemetry OTLP HTTP username"
}
variable "infra_otelcol_otlphttp_password" {
  description = "OpenTelemetry OTLP HTTP password"
  sensitive   = true
}
variable "infra_otelcol_version" {
  description = "OpenTelemetry Collector Helm chart version"
}

# Storage
variable "storage_bucket_prefix" {
  description = "Storage buckets prefix"
}
variable "storage_bucket_names" {
  default     = []
  type        = list(string)
  description = "Storage bucket names (excluding prefix)"
}
variable "storage_bucket_options" {
  default = {}
  type = map(object({
    encryption = optional(object({
      algorithm = string
    }), {
      algorithm = "PLAINTEXT"
    })
    versioning = optional(object({
      status = string
    }), {
      status = "DISABLED"
    })
  }))
  description = "Storage bucket options (map of bucket name to options)"
}
variable "storage_bucket_rules" {
  default = {}
  type = map(list(object({
    id     = string
    status = string
    filter = optional(object({
      prefix = string
    }))
    expiration = optional(object({
      days = number
    }))
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })))
    noncurrent_version_expiration = optional(object({
      noncurrent_days = number
    }))
  })))
  description = "Storage bucket lifecycle rules (map of bucket name to list of rules)"
}

# Uptime checks
variable "uptime_check_urls" {
  default     = []
  type        = list(string)
  description = "Uptime check HTTPS URLs"
}
variable "uptime_frequency" {
  description = "Uptime check frequency (ms)"
}
variable "uptime_timeout" {
  description = "Uptime check timeout (ms)"
}

# VPN
variable "vpn_machine_type" {
  description = "VPN instance machine type"
}
variable "vpn_zones" {
  default     = []
  type        = list(string)
  description = "VPN instance zones (e.g. us-east1-b, europe-west1-b)"
}
variable "vpn_cacert" {
  description = "VPN certificate authority (PEM-encoded)"
  sensitive   = true
}
variable "vpn_servercert" {
  description = "VPN server certificate (PEM-encoded)"
  sensitive   = true
}
variable "vpn_serverkey" {
  description = "VPN server key (PEM-encoded)"
  sensitive   = true
}
