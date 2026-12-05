# live/backend-vpc/main.tf
module "vpc" {
  source  = "../../modules/vpc"

  name                = "hub-vpc"
  cidr_block          = "10.0.0.0/16"
  azs                 = var.azs
  public_subnet_cidrs = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnet_cidrs = ["10.0.254.0/24", "10.0.255.0/24"]
  create_internet_gateway = true
  create_nat_gateway  = true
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