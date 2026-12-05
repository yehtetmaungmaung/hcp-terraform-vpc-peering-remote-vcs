data "terraform_remote_state" "hub_vpc" {
  backend = "local"
  config = {
    path = "../hub-vpc/terraform.tfstate"
  }
}

data "terraform_remote_state" "spoke_vpc_1" {
  backend = "local"
  config = {
    path = "../spoke-vpc-1/terraform.tfstate"
  }
}


# requester's side of connection
resource "aws_vpc_peering_connection" "hub_spoke_1_peer" {
  vpc_id      = data.terraform_remote_state.hub_vpc.outputs.vpc_id
  peer_vpc_id = data.terraform_remote_state.spoke_vpc_1.outputs.vpc_id
  peer_region = "ap-southeast-1"
  auto_accept = false

  tags = {
    Name = "hub-spoke-1-peering-requester"
  }
}

# accepter's side of connection
resource "aws_vpc_peering_connection_accepter" "hub_spoke_1_peer" {
  #   provider                  = aws.spoke-1
  region                    = "ap-southeast-1"
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_spoke_1_peer.id
  auto_accept               = true

  tags = {
    Side = "hub-spoke-1-peering-accepter"
  }
}

resource "aws_vpc_peering_connection_options" "hub_spoke_1_peer_requester" {

  # As options can't be set until the connection has been accepted
  # create an explicit dependency on the accepter.
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.hub_spoke_1_peer.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_vpc_peering_connection_options" "hub_spoke_1_peer_accepter" {
  provider = aws.spoke-1

  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.hub_spoke_1_peer.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "hub_to_spoke_1" {
    count = length(data.terraform_remote_state.hub_vpc.outputs.private_route_table_ids)
  route_table_id            = data.terraform_remote_state.hub_vpc.outputs.private_route_table_ids[count.index]
  destination_cidr_block    = data.terraform_remote_state.spoke_vpc_1.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_spoke_1_peer.id
}

resource "aws_route" "spoke_1_to_hub" {
  provider = aws.spoke-1
  count = length(data.terraform_remote_state.spoke_vpc_1.outputs.private_route_table_ids)
  route_table_id            = data.terraform_remote_state.spoke_vpc_1.outputs.private_route_table_ids[count.index]
  destination_cidr_block    = data.terraform_remote_state.hub_vpc.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_spoke_1_peer.id
  
}