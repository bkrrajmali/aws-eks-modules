###############################################################################
# IAM role for Kubernetes service accounts (IRSA)
#
# A pod running as one of var.service_accounts gets a projected token from the
# cluster's OIDC issuer; STS swaps it for this role's credentials. Any other
# service account (or anything outside the cluster) can't assume the role.
###############################################################################

locals {
  # Condition keys use the issuer without the scheme: oidc.eks.<region>.amazonaws.com/id/<ID>
  issuer = replace(var.oidc_issuer_url, "https://", "")
}

data "aws_iam_policy_document" "assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.issuer}:sub"
      values   = [for sa in var.service_accounts : "system:serviceaccount:${sa}"]
    }
  }
}

resource "aws_iam_role" "role" {
  name               = var.name
  description        = "IRSA for ${join(", ", var.service_accounts)}"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.policy_arns)

  role       = aws_iam_role.role.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  count = var.inline_policy_json == null ? 0 : 1

  name   = "${var.name}-inline"
  role   = aws_iam_role.role.id
  policy = var.inline_policy_json
}
