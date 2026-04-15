terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_project_service" "services" {
  for_each = toset([
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "bigquery.googleapis.com",
    "aiplatform.googleapis.com",
    "cloudbuild.googleapis.com"
  ])

  project = var.project_id
  service = each.value
}

resource "google_service_account" "app_sa" {
  account_id   = "support-agent-sa"
  display_name = "Support Agent Service Account"
}

resource "google_bigquery_dataset" "dataset" {
  dataset_id = var.dataset_id
  location   = "US"
}

resource "google_bigquery_table" "orders" {
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  table_id   = "orders"

  schema = jsonencode([
    {
      name = "order_id"
      type = "STRING"
      mode = "REQUIRED"
    },
    {
      name = "customer_name"
      type = "STRING"
      mode = "NULLABLE"
    },
    {
      name = "order_status"
      type = "STRING"
      mode = "NULLABLE"
    },
    {
      name = "estimated_delivery_date"
      type = "DATE"
      mode = "NULLABLE"
    },
    {
      name = "last_updated"
      type = "TIMESTAMP"
      mode = "NULLABLE"
    }
  ])
}

resource "google_project_iam_member" "bq_data_viewer" {
  project = var.project_id
  role    = "roles/bigquery.dataViewer"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_project_iam_member" "bq_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_project_iam_member" "vertex_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_cloud_run_v2_service" "app" {
  name     = var.service_name
  location = var.region

  template {
    service_account = google_service_account.app_sa.email

    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      env {
        name  = "GCP_PROJECT_ID"
        value = var.project_id
      }

      env {
        name  = "GCP_REGION"
        value = var.region
      }

      env {
        name  = "BQ_DATASET"
        value = var.dataset_id
      }

      env {
        name  = "BQ_TABLE"
        value = "orders"
      }

      env {
        name  = "VERTEX_MODEL"
        value = "gemini-1.5-pro"
      }
    }
  }

  depends_on = [google_project_service.services]
}

resource "google_cloud_run_service_iam_member" "public_access" {
  location = google_cloud_run_v2_service.app.location
  service  = google_cloud_run_v2_service.app.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}