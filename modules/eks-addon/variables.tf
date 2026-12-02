variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  description = "Cluster version, used to pick the newest compatible add-on version."
  type        = string
}

variable "addon_name" {
  description = "e.g. amazon-cloudwatch-observability"
  type        = string
}

variable "addon_version" {
  description = "Pin a version. null = newest version for the cluster's Kubernetes version."
  type        = string
  default     = null
}

variable "service_account_role_arn" {
  description = "IRSA role for the add-on's service account. null = none (falls back to the node role)."
  type        = string
  default     = null
}

variable "configuration_values" {
  description = "Add-on configuration as a JSON string (jsonencode({...}))."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
