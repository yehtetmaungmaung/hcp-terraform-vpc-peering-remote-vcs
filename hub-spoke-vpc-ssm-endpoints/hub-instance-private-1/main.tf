data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"] # Amazon's official owner alias

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-arm64"] # Matches x86_64 architecture for AL2023
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["arm64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_security_group" "hub_instance_sg" {
  name        = "hub-instance-sg"
  description = "Security group for the hub instance"
  vpc_id      = var.vpc_id
}


# HUB private instance security group egress rule to allow traffic to the VPC endpoints
resource "aws_vpc_security_group_egress_rule" "endpoint_access" {
    security_group_id = aws_security_group.hub_instance_sg.id
    ip_protocol       = "tcp"
    from_port         = 443
    to_port           = 443
    description        = "Allow outbound HTTPS traffic to VPC endpoints"
    referenced_security_group_id = var.endpoint_sg_id
}


# VPC Endpoint Security Group Ingress Rule to allow traffic from the hub instance security group
resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = var.endpoint_sg_id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  description       = "Allow inbound HTTPS traffic from the hub instance to VPC endpoints"
    referenced_security_group_id = aws_security_group.hub_instance_sg.id
}

#############################################################################
### Instance profile and IAM role for the hub instance to access SSM     ###
#############################################################################

### IAM role for EC2 instance to access SSM
resource "aws_iam_role" "ec2_ssm_role" {
  name = "ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "frontend-ec2-ssm-role"
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_role_policy_attachment" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_s3_role_policy_attachment" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_instance_profile" "ec2_ssm_instance_profile" {
  name = "frontend-ec2-ssm-instance-profile"
  role = aws_iam_role.ec2_ssm_role.name
}


#############################################################################
### Instance in Hub VPC                                                   ###
#############################################################################

resource "aws_instance" "hub_instance" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = "t4g.micro"
  subnet_id = var.subnet_id
  vpc_security_group_ids = [aws_security_group.hub_instance_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_ssm_instance_profile.name

  tags = {
    Name = "hub-instance-private-1"
  }
}


