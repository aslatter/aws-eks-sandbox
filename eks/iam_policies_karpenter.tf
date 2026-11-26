
# karpenter policies, matching the structure of the
# up-stream cloud-formation template

resource "aws_iam_policy" "karpenter-node-lifecycle" {
  name   = "karpenter-node-lifecycle-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-node-lifecycle.json
}

resource "aws_iam_policy" "karpenter-iam-integration" {
  name   = "karpenter-iam-integration-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-iam-integration.json
}

resource "aws_iam_policy" "karpenter-eks-integration" {
  name   = "karpenter-eks-integration-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-eks-integration.json
}

resource "aws_iam_policy" "karpenter-interruption" {
  name   = "karpenter-interruption-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-interruption.json
}

resource "aws_iam_policy" "karpenter-zonal-shift" {
  name   = "karpenter-zonal-shift-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-zonal-shift.json
}

resource "aws_iam_policy" "karpenter-resource-discovery" {
  name   = "karpenter-resource-discovery-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.karpenter-resource-discovery.json
}


data "aws_iam_policy_document" "karpenter-node-lifecycle" {
  statement {
    sid    = "AllowScopedEC2InstanceAccessActions"
    effect = "Allow"
    resources = [
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}::image/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}::snapshot/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:security-group/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:subnet/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:capacity-reservation/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:placement-group/*",
    ]
    actions = [
      "ec2:RunInstances",
      "ec2:CreateFleet"
    ]
  }
  statement {
    sid       = "AllowScopedEC2LaunchTemplateAccessActions"
    effect    = "Allow"
    resources = ["arn:${data.aws_partition.current.partition}:ec2:${var.region}:${var.aws_account_id}:launch-template/*"]
    actions = [
      "ec2:RunInstances",
      "ec2:CreateFleet"
    ]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/kubernetes.io/cluster/${aws_eks_cluster.main.name}"
      values   = ["owned"]
    }
    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/karpenter.sh/nodepool"
      values   = ["*"]
    }
  }
  statement {
    sid    = "AllowScopedEC2InstanceActionsWithTags"
    effect = "Allow"
    resources = [
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:fleet/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:instance/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:volume/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:network-interface/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:launch-template/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:spot-instances-request/*"
    ]
    actions = [
      "ec2:RunInstances",
      "ec2:CreateFleet",
      "ec2:CreateLaunchTemplate"
    ]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/kubernetes.io/cluster/${aws_eks_cluster.main.name}"
      values   = ["owned"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/eks:eks-cluster-name"
      values   = ["${aws_eks_cluster.main.name}"]
    }
    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/karpenter.sh/nodepool"
      values   = ["*"]
    }
  }
  statement {
    sid    = "AllowScopedResourceCreationTagging"
    effect = "Allow"
    resources = [
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:fleet/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:instance/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:volume/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:network-interface/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:launch-template/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:spot-instances-request/*"
    ]
    actions = ["ec2:CreateTags"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/kubernetes.io/cluster/${aws_eks_cluster.main.name}"
      values   = ["owned"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:RequestTag/eks:eks-cluster-name"
      values   = ["${aws_eks_cluster.main.name}"]
    }
    condition {
      test     = "StringLike"
      variable = "aws:RequestTag/karpenter.sh/nodepool"
      values   = ["*"]
    }
    condition {
      test     = "StringEquals"
      variable = "ec2:CreateAction"
      values = [
        "RunInstances",
        "CreateFleet",
        "CreateLaunchTemplate"
      ]
    }
  }
  statement {
    sid       = "AllowScopedResourceTagging"
    effect    = "Allow"
    resources = ["arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:instance/*"]
    actions   = ["ec2:CreateTags"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/kubernetes.io/cluster/${aws_eks_cluster.main.name}"
      values   = ["owned"]
    }
    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/karpenter.sh/nodepool"
      values   = ["*"]
    }
    condition {
      test     = "StringEqualsIfExists"
      variable = "aws:RequestTag/eks:eks-cluster-name"
      values   = ["${aws_eks_cluster.main.name}"]
    }
    condition {
      test     = "ForAllValues:StringEquals"
      variable = "aws:TagKeys"
      values = [
        "eks:eks-cluster-name",
        "karpenter.sh/nodeclaim",
        "Name"
      ]
    }
  }
  statement {
    sid    = "AllowScopedDeletion"
    effect = "Allow"
    resources = [
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:instance/*",
      "arn:${data.aws_partition.current.partition}:ec2:${var.region}:*:launch-template/*"
    ]
    actions = [
      "ec2:TerminateInstances",
      "ec2:RebootInstances",
      "ec2:DeleteLaunchTemplate"
    ]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/kubernetes.io/cluster/${aws_eks_cluster.main.name}"
      values   = ["owned"]
    }
    condition {
      test     = "StringLike"
      variable = "aws:ResourceTag/karpenter.sh/nodepool"
      values   = ["*"]
    }
  }
}

data "aws_iam_policy_document" "karpenter-iam-integration" {
  statement {
    sid       = "AllowPassingInstanceRole"
    effect    = "Allow"
    resources = [aws_iam_role.node.arn]
    actions   = ["iam:PassRole"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values = [
        "ec2.amazonaws.com",
        "ec2.amazonaws.com.cn"
      ]
    }
  }
  # AllowScopedInstanceProfileCreationActions - not needed
  # AllowScopedInstanceProfileTagActions - not needed
  # AllowScopedInstanceProfileActions - not needed
}

data "aws_iam_policy_document" "karpenter-eks-integration" {
  statement {
    sid       = "AllowAPIServerEndpointDiscovery"
    effect    = "Allow"
    resources = ["arn:${data.aws_partition.current.partition}:eks:${var.region}:${var.aws_account_id}:cluster/${aws_eks_cluster.main.name}"]
    actions   = ["eks:DescribeCluster"]
  }
}

data "aws_iam_policy_document" "karpenter-interruption" {
  statement {
    sid       = "AllowInterruptionQueueActions"
    effect    = "Allow"
    resources = [aws_sqs_queue.queue["karpenterEvents"].arn]
    actions = [
      "sqs:DeleteMessage",
      "sqs:GetQueueUrl",
      "sqs:ReceiveMessage"
    ]
  }
}

data "aws_iam_policy_document" "karpenter-zonal-shift" {
  statement {
    sid       = "AllowZonalShiftStatusReadOnly"
    effect    = "Allow"
    resources = ["*"]
    actions   = ["arc-zonal-shift:GetManagedResource"]
    condition {
      test     = "StringEquals"
      variable = "arc-zonal-shift:ResourceIdentifier"
      values   = [aws_eks_cluster.main.arn]
    }
  }
}

data "aws_iam_policy_document" "karpenter-resource-discovery" {
  statement {
    sid       = "AllowRegionalReadActions"
    effect    = "Allow"
    resources = ["*"]
    actions = [
      "ec2:DescribeCapacityReservations",
      "ec2:DescribeImages",
      "ec2:DescribeInstances",
      "ec2:DescribeInstanceStatus",
      "ec2:DescribeInstanceTypeOfferings",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeLaunchTemplates",
      "ec2:DescribePlacementGroups",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSpotPriceHistory",
      "ec2:DescribeSubnets"
    ]
    # up-stream has region-restrictions here.
    # I don't think I care?
  }
  statement {
    sid       = "AllowSSMReadActions"
    effect    = "Allow"
    resources = ["arn:${data.aws_partition.current.partition}:ssm:${var.region}::parameter/aws/service/*"]
    actions   = ["ssm:GetParameter"]
  }
  statement {
    sid       = "AllowPricingReadActions"
    effect    = "Allow"
    resources = ["*"]
    actions   = ["pricing:GetProducts"]
  }
  statement {
    sid       = "AllowUnscopedInstanceProfileListAction"
    effect    = "Allow"
    resources = ["*"]
    actions   = ["iam:ListInstanceProfiles"]
  }
  statement {
    sid       = "AllowInstanceProfileReadActions"
    effect    = "Allow"
    resources = ["arn:${data.aws_partition.current.partition}:iam::${var.aws_account_id}:instance-profile/*"]
    actions   = ["iam:GetInstanceProfile"]
  }
}
