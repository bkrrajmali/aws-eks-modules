###############################################################################
# One EKS add-on that needs more than a name: an IRSA role and/or settings.
# (Plain add-ons go in the eks module's `addons` list.)
###############################################################################

data "aws_eks_addon_version" "addon" {
  count = var.addon_version == null ? 1 : 0

  addon_name         = var.addon_name
  kubernetes_version = var.kubernetes_version
  most_recent        = true
}

resource "aws_eks_addon" "addon" {
  cluster_name                = var.cluster_name
  addon_name                  = var.addon_name
  addon_version               = coalesce(var.addon_version, try(data.aws_eks_addon_version.addon[0].version, null))
  service_account_role_arn    = var.service_account_role_arn
  configuration_values        = var.configuration_values
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  tags                        = var.tags
}
