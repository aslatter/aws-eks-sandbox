
data "aws_eks_addon_version" "csi" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = local.cluster_version
}

resource "aws_eks_addon" "csi" {
  cluster_name  = local.cluster_name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = data.aws_eks_addon_version.csi.version

  configuration_values = jsonencode({
    controller : {
      extraVolumeTags : local.default_tags
    }
  })

  depends_on = [
    // internally, AWS applies a helm-chart with a deployment
    // and waits for it to become ready, which can't happen
    // until after we have nodes so we may as well wait for that.
    kubectl_manifest.karpenter_node_pool,
  ]
}
