data "tfe_outputs" "frontend" {
  organization = "var.organization"
  workspace = var.frontend_workspace
}


data "tfe_outputs" "backend" {
  organization = "var.organization"
  workspace = var.backend_workspace
}

resource "aws_vpc_peering_connection" "frontend_backend" {
  vpc_id        = data.tfe_outputs.frontend.values.vpc_id
  peer_vpc_id   = data.tfe_outputs.backend.values.vpc_id
  peer_region   = var.aws_region
  auto_accept   = true

  tags = {
    Name = "frontend-to-backend"
  }
}

resource "aws_route" "frontend_to_backend" {
  for_each = toset(data.tfe_outputs.frontend.values.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.tfe_outputs.backend.values.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend.id
}

resource "aws_route" "backend_to_frontend" {
  for_each = toset(data.tfe_outputs.backend.values.private_route_table_ids)

  route_table_id            = each.value
  destination_cidr_block    = data.tfe_outputs.frontend.values.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.frontend_backend.id
}
