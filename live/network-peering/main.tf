data "tfe_outputs" "frontend_vpc" {
  organization = var.organization
  workspace = var.frontend_workspace
}


data "tfe_outputs" "backend_vpc" {
  organization = var.organization
  workspace = var.backend_workspace
}

resource "aws_vpc_peering_connection" "frontend_backend" {
  vpc_id        = data.tfe_outputs.frontend_vpc.nonsensitive_vaules.vpc_id
  peer_vpc_id   = data.tfe_outputs.backend_vpc.nonsensitive_vaules.vpc_id
  peer_region   = var.aws_region
  auto_accept   = true

  tags = {
    Name = "frontend-to-backend"
  }
}

resource "aws_route" "frontend_to_backend" {
  for_each = toset(data.tfe_outputs.frontend_vpc.nonsensitive_vaules.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.tfe_outputs.backend_vpc.nonsensitive_vaules.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend_vpc.id
}

resource "aws_route" "backend_to_frontend" {
  for_each = toset(data.tfe_outputs.backend_vpc.nonsensitive_vaules.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.tfe_outputs.frontend_vpc.nonsensitive_vaules.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend_vpc.id
}
