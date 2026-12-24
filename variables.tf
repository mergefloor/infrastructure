variable "gitops_app_id" {
  type = string
}

variable "gitops_installation_id" {
  type = string
}

variable "gitops_app_key" {
  type      = string
  sensitive = true
}
