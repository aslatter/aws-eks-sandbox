
// custom IAM policies

// We attach this policy to both the CNI-controller and the EKS control-plane
// itself. AWS IAM does support conditionally-allowing access to ENIs based
// on resource-tags, but EKS doesn't give us any way to apply such tags, so
// instead we throw in a "deny" policy based on ENI-subnet.
data "aws_iam_policy_document" "restrict_eni_access" {
  // scope ENI actions to the private subnets.
  statement {
    effect    = "Deny"
    actions   = ["*"]
    resources = ["arn:${data.aws_partition.current.partition}:ec2:*:*:subnet/*"]
    condition {
      test     = "StringNotEquals"
      variable = "ec2:SubnetID"
      values   = aws_subnet.private[*].id
    }
  }
}

resource "aws_iam_policy" "restrict_eni_access" {
  name   = "restrict_eni_access-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.restrict_eni_access.json
}

// This is the policy we attach to the role used by the AWS
// Load Balancer Controller.
//
// https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.5.4/docs/install/iam_policy.json
//
// This is extremely cut-down from the above policy, as we only
// wish to use the lb-controller to register back-ends with an existing
// NLB (as opposed to completely manage NLBs and ALBs on our behalf).
//
// Evaluating/creating a policy that would allow creating load-balancers
// from a principle running in the cluster seems like it would be hard.
data "aws_iam_policy_document" "lb_controler" {
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeAccountAttributes",
      "ec2:DescribeAddresses",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcPeeringConnections",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeInstances",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeTags",
      "ec2:GetCoipPoolUsage",
      "ec2:DescribeCoipPools",
      "elasticloadbalancing:DescribeLoadBalancers",
      "elasticloadbalancing:DescribeLoadBalancerAttributes",
      "elasticloadbalancing:DescribeListeners",
      "elasticloadbalancing:DescribeListenerCertificates",
      "elasticloadbalancing:DescribeSSLPolicies",
      "elasticloadbalancing:DescribeRules",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetGroupAttributes",
      "elasticloadbalancing:DescribeTargetHealth",
      "elasticloadbalancing:DescribeTags"
    ]
    resources = ["*"]
  }
  statement {
    effect = "Allow"
    actions = [
      "elasticloadbalancing:RegisterTargets",
      "elasticloadbalancing:DeregisterTargets"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "lb_controler" {
  name   = "lb_controler-${local.entropy}"
  path   = "/deployment/"
  policy = data.aws_iam_policy_document.lb_controler.json
}

//
// Node Role
//
// This policy is a bit different from the others, as it
// is the role assumed by our underlying VMs. It should
// be kept as small as possible, as any pod using
// host-networking can grab the credentials for this role
// through the VM IMDS endpoint.
//
// We cannot disable the IMDS endpoint as this is how the
// VM itself can do things like pull-images (and the pod-
// identity-agent uses the node-role to get auth-tokens).
//

data "aws_iam_policy_document" "node_assume_role_policy" {
  statement {
    sid     = "EKSNodeAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.aws_account_id]
    }
  }
}

resource "aws_iam_role" "node" {
  name_prefix = "eks_node_role-"
  path        = "/deployment/"
  // path
  description = "EKS node role"

  assume_role_policy    = data.aws_iam_policy_document.node_assume_role_policy.json
  permissions_boundary  = var.iam_permission_boundary
  force_detach_policies = true
}

// https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group
resource "aws_iam_role_policy_attachment" "node" {
  for_each = toset([
    // required EKS policies
    "AmazonEKSWorkerNodePolicy",
    "AmazonEC2ContainerRegistryReadOnly",
    "AmazonSSMManagedInstanceCore",
  ])

  policy_arn = "${local.iam_role_policy_prefix}/${each.value}"
  role       = aws_iam_role.node.name
}

resource "aws_iam_instance_profile" "node" {
  name_prefix = "eks_node-"
  path        = "/deployment/"
  role        = aws_iam_role.node.name
}
