# live/backend-vpc/main.tf
module "vpc" {
  source = "../../modules/vpc"

  name                = "backend"
  cidr_block          = "192.168.0.0/16"
  azs                 = ["ap-southeast-1a", "ap-southeast-1b"]
  public_subnet_cidrs = ["192.168.0.0/24", "192.168.1.0/24"]
  private_subnet_cidrs = ["192.168.10.0/24", "192.168.11.0/24"]
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "vpc_cidr" {
  value = module.vpc.vpc_cidr
}

output "private_route_table_ids" {
  value = module.vpc.private_route_table_ids
}