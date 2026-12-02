variable "name" {
  description = "IAM role name."
  type        = string
}

variable "oidc_provider_arn" {
  description = "The cluster's IAM OIDC provider ARN (module eks output oidc_provider_arn)."
  type        = string
}

variable "oidc_issuer_url" {
  description = "The cluster's OIDC issuer URL (module eks output oidc_issuer_url)."
  type        = string
}

variable "service_accounts" {
  description = "Service accounts allowed to assume the role, as \"namespace:name\"."
  type        = list(string)
}

variable "policy_arns" {
  description = "Managed policy ARNs to attach."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy document (JSON)."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
