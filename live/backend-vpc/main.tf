# live/backend-vpc/main.tf
module "vpc" {
  source  = "app.terraform.io/yehtetmaungmaung/vpc/yehtetmaungmaung"
  version = "1.0.0"

  name                = "backend"
  cidr_block          = "192.168.0.0/16"
  azs                 = ["us-east-1a", "us-east-1b"]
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