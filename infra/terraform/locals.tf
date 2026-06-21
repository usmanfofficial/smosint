# ------------------------------------------------------------------------------
# Locals & shared data sources
# ------------------------------------------------------------------------------

locals {
  name   = "${var.project_name}-${var.environment}"
  azs    = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Two subnet tiers: public (ALB, NAT) and private (ECS tasks).
  public_subnet_cidrs  = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnet_cidrs = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 100)]
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}
