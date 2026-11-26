
variable "aws_account_id" {
  type = string
}

variable "assume_role" {
  type        = string
  description = "IAM role to assume when calling AWS APIs"
}

# https://github.com/kubernetes-sigs/aws-load-balancer-controller/releases
variable "lb_controller_chart_version" {
  type    = string
  default = "3.7.0"
}

# https://github.com/envoyproxy/gateway/releases
variable "envoy_gateway_chart_version" {
  type    = string
  default = "1.10.0"
}

# https://github.com/aws/karpenter-provider-aws/releases
variable "karpenter_chart_version" {
  type    = string
  default = "1.15.3"
}