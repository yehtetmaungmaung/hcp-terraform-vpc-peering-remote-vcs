variable "region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "endpoint_sg_id" {
  type = string
  description = "Security group ID for the VPC endpoints"
}

variable "subnet_id" {
  type = string
  description = "[Private] Subnet ID for the hub instance"
}