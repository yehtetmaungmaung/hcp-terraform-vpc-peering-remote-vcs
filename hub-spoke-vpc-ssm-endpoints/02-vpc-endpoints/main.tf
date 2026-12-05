resource "aws_security_group" "endpoints_sg" {
  name        = "endpoints-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = var.vpc_id

  tags = {
    Name = "endpoints-sg"
  }
}

# resource "aws_security_group_rule" "endpoints_sg_rule" {
#   type                     = "ingress"
#   from_port                = 443
#   to_port                  = 443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.endpoints_sg.id
#   source_security_group_id = var.ec2_sg_id
# }

resource "aws_security_group_rule" "endpoints_sg_rule" {
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.endpoints_sg.id
  cidr_blocks              = ["0.0.0.0/0"]
}
resource "aws_vpc_endpoint" "ssm" {
  for_each            = toset(["ssm", "ssmmessages", "ec2messages"])
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.endpoints_sg.id]
  subnet_ids          = var.endpoint_subnet_ids
  private_dns_enabled = true

  tags = {
    Name = "ssm-endpoint"
  }
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.endpoints_sg.id]
  subnet_ids          = var.endpoint_subnet_ids

   private_dns_enabled = true

  dns_options {
    # false = in-VPC traffic ALSO resolves to the interface endpoint.
    # true  = only on-prem / inbound resolver queries get the private IPs,
    #         in-VPC traffic keeps using the gateway endpoint (needs one to exist).
    private_dns_only_for_inbound_resolver_endpoint = false
  }

  tags = {
    Name = "s3-endpoint"
  }
}