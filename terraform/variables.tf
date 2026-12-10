# region AWS
variable "aws_region" {
  type    = string
  default = "us-east-1"
}

# DB Password
variable "db_password" {
  type      = string
  sensitive = true
}

# ID VPC
variable "vpc_id" {
  type = string
}

# VPC CIDR
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

# AMI Trabajador
variable "trabajador_ami" {
  type = string
}
