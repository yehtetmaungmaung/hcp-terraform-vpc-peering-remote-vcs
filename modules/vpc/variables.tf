# modules/vpc/variables.tf
variable "name" {
  type = string
}

variable "cidr_block" {
  type = string
}

variable "enable_dns_support" {
  type    = bool
  default = true
}

variable "enable_dns_hostnames" {
  type    = bool
  default = true
}

variable "public_subnet_cidrs" {
  type = list(string)
  default = []
}

variable "private_subnet_cidrs" {
  type = list(string)
  default = []
}

variable "azs" {
  type = list(string)
}

variable "create_internet_gateway" {
  type    = bool
}

variable "create_nat_gateway" {
  type    = bool
}