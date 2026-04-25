data "aws_caller_identity" "current" {}

output "dx_gateway_id" {
  value = aws_dx_gateway.dxgw.id
}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "vpc_cidr" {
  value = var.vpc_cidr
}
