variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "service_name" {
  type    = string
  default = "gcp-ai-support-agent"
}

variable "dataset_id" {
  type    = string
  default = "support_demo"
}