variable "name" {
  description = "IAM role name."
  type        = string
}

variable "github_repository" {
  description = "\"owner/repo\" of the application repository, exactly as on GitHub (case-sensitive)."
  type        = string
}

variable "github_branch" {
  description = "Only workflows running on this branch may assume the role."
  type        = string
  default     = "main"
}

variable "create_oidc_provider" {
  description = "An account holds one GitHub OIDC provider. Leave false if it already exists (e.g. for your Terraform pipeline)."
  type        = bool
  default     = false
}

variable "ecr_repository_arns" {
  description = "The only ECR repositories the pipeline may push to."
  type        = list(string)
}

variable "eks_cluster_name" {
  description = "The only cluster the pipeline may describe / deploy to."
  type        = string
}

variable "kubernetes_groups" {
  description = "Kubernetes groups for the EKS access entry. Bind them to a namespaced Role in the cluster. [] = no access entry."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
