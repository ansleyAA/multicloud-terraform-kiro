variable "gcp_project" {
  description = "GCP project ID"
}

variable "gcp_region" {
  default = "us-west1"
}

variable "vpc_cidr" {
  default = "10.1.0.0/16"
}

variable "subnet_cidr" {
  default = "10.1.1.0/24"
}

variable "aws_account_id" {
  description = "AWS account ID (from aws/outputs.tf)"
}

variable "aws_vpc_cidr" {
  description = "AWS VPC CIDR to advertise back (from aws/outputs.tf)"
  default     = "10.0.0.0/16"
}

variable "activation_key" {
  description = "Activation key from AWS Interconnect CLI step"
  sensitive   = true
}
