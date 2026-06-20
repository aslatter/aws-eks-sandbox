
variable "aws_account_id" {
  type = string
}

variable "assume_role" {
  type        = string
  description = "IAM role to assume when calling AWS APIs"
}

# https://github.com/kubernetes-sigs/metrics-server/releases
variable "k8s_metrics_chart_version" {
  type    = string
  default = "3.13.0"
}

variable "k8s_metrics_image_tag" {
  type    = string
  default = "v0.8.1"
}

# https://github.com/kubernetes-sigs/aws-load-balancer-controller/releases
variable "lb_controller_chart_version" {
  type    = string
  default = "3.0.0"
}

# https://github.com/envoyproxy/gateway/releases
variable "envoy_gateway_chart_version" {
  type    = string
  default = "1.7.0"
}

variable "karpenter_chart_version" {
  type    = string
  default = "1.9.0"
}