data "terraform_remote_state" "frontend" {
  backend = "s3"

  config = {
    bucket = "your-terraform-state-bucket"
    key    = "frontend-vpc/terraform.tfstate"
    region = "ap-southeast-1"
  }
}

data "terraform_remote_state" "backend" {
  backend = "s3"

  config = {
    bucket = "your-terraform-state-bucket"
    key    = "backend-vpc/terraform.tfstate"
    region = "ap-southeast-1"
  }
}

resource "aws_vpc_peering_connection" "frontend_backend" {
  vpc_id        = data.terraform_remote_state.frontend.outputs.vpc_id
  peer_vpc_id   = data.terraform_remote_state.backend.outputs.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = true

  tags = {
    Name = "frontend-to-backend"
  }
}

resource "aws_route" "frontend_to_backend" {
  for_each = toset(data.terraform_remote_state.frontend.outputs.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.terraform_remote_state.backend.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend.id
}

resource "aws_route" "backend_to_frontend" {
  for_each = toset(data.terraform_remote_state.backend.outputs.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.terraform_remote_state.frontend.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend.id
}
