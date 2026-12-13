// OVH storage buckets
resource "ovh_cloud_storage_object_bucket" "ovh_bucket" {
  for_each     = toset(var.storage_bucket_names)
  service_name = var.ovh_project_id
  region       = var.ovh_region
  name         = "${var.storage_bucket_prefix}-${each.value}"
  encryption   = try(var.storage_bucket_options[each.value].encryption, null)
  versioning   = try(var.storage_bucket_options[each.value].versioning, null)
}

// OVH storage buckets lifecycle rules
resource "ovh_cloud_storage_object_bucket_lifecycle" "ovh_bucket_lifecycle" {
  for_each     = var.storage_bucket_rules
  service_name = ovh_cloud_storage_object_bucket.ovh_bucket[each.key].service_name
  bucket_id    = ovh_cloud_storage_object_bucket.ovh_bucket[each.key].id
  rules        = each.value
}

// GCS bucket for project files
resource "google_storage_bucket" "gcs_bucket_project" {
  name                        = var.gcp_project_id
  project                     = var.gcp_project_id
  location                    = var.gcp_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
}

// GCS buckets for backups
resource "google_storage_bucket" "gcs_bucket" {
  for_each                    = toset(var.storage_bucket_names)
  name                        = "${var.storage_bucket_prefix}-${each.value}"
  project                     = var.gcp_project_id
  location                    = var.gcp_region
  storage_class               = "COLDLINE"
  uniform_bucket_level_access = true
}

// Service Account with Storage Object Admin role
resource "google_service_account" "gcs_sa" {
  account_id   = "storage-writer"
  project      = var.gcp_project_id
  display_name = "Cloud Storage Writer"
}
resource "google_project_iam_member" "gcs_sa_iam_object_admin" {
  project = var.gcp_project_id
  role    = "roles/storage.objectAdmin"
  member  = "serviceAccount:${google_service_account.gcs_sa.email}"
}
