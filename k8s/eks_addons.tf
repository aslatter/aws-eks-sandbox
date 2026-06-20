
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
    kubectl_manifest.karpenter_node_pool,
  ]
}

data "aws_eks_addon_version" "metrics-server" {
  addon_name         = "metrics-server"
  kubernetes_version = local.cluster_version
}

resource "aws_eks_addon" "metrics-server" {
  cluster_name  = local.cluster_name
  addon_name    = "metrics-server"
  addon_version = data.aws_eks_addon_version.metrics-server.version

  configuration_values = jsonencode({
    containerPort : 4443
  })

  depends_on = [
    kubectl_manifest.karpenter_node_pool,
  ]
}
