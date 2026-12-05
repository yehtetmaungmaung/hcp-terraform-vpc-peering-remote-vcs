variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where the endpoints will be created"
}

# variable "ec2_sg_id" {
#   type        = string
#   description = "The ID of the security group associated with the EC2 instances"
#   default     = null
# }

variable "region" {
  type        = string
  description = "The AWS region where the VPC and endpoints are located"
}

variable "endpoint_subnet_ids" {
  type        = list(string)
  description = "A list of subnet IDs where the VPC endpoints will be created"
}