###############################################################################
# Deploy role for an application's GitHub Actions pipeline (OIDC, no keys).
#
# Trust:   only workflows in var.github_repository running on var.github_branch.
#          Pull requests, forks, other branches and IAM users can't assume it.
# AWS:     push/pull ONLY the given ECR repos; describe ONLY the given cluster.
# EKS:     access entry -> var.kubernetes_groups, with NO access policy. What the
#          group may do is defined by a Role/RoleBinding inside the cluster
#          (e.g. one namespace), so the pipeline never gets cluster-admin.
###############################################################################

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  tags           = var.tags
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
  allowed_subject   = "repo:${var.github_repository}:ref:refs/heads/${var.github_branch}"
  cluster_arn       = "arn:${data.aws_partition.current.partition}:eks:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:cluster/${var.eks_cluster_name}"
}

resource "aws_iam_role" "deploy" {
  name                 = var.name
  description          = "GitHub Actions deploy role for ${var.github_repository} (${var.github_branch} only)"
  max_session_duration = 3600
  tags                 = var.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = local.oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = local.allowed_subject
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "deploy" {
  name = "ecr-push-eks-describe"
  role = aws_iam_role.deploy.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "EcrLogin"
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*" # this action does not support resource-level permissions
      },
      {
        Sid    = "EcrPushPull"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:DescribeImages",
          "ecr:GetDownloadUrlForLayer",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
        ]
        Resource = var.ecr_repository_arns
      },
      {
        Sid      = "DescribeCluster"
        Effect   = "Allow"
        Action   = ["eks:DescribeCluster"]
        Resource = local.cluster_arn
      },
    ]
  })
}

resource "aws_eks_access_entry" "deploy" {
  count = length(var.kubernetes_groups) > 0 ? 1 : 0

  cluster_name      = var.eks_cluster_name
  principal_arn     = aws_iam_role.deploy.arn
  kubernetes_groups = var.kubernetes_groups
  type              = "STANDARD"
  tags              = var.tags
}
