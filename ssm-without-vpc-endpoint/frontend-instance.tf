data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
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

  filter {
    name = "state"
    values = ["available"]
    }
}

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

resource "aws_iam_instance_profile" "ec2_ssm_instance_profile" {
  name = "frontend-ec2-ssm-instance-profile"
  role = aws_iam_role.ec2_ssm_role.name
}

### Security group for EC2 instance
resource "aws_security_group" "frontend_sg" {
  name        = "frontend-private-instance-sg"
  description = "sg for ssm access"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "frontend_sg_egress" {
  security_group_id = aws_security_group.frontend_sg.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4 = "0.0.0.0/0"
  tags = {
    Name = "allow port 443 egress to internet for SSM access"
  }
}

#### EC2 instance
resource "aws_instance" "frontend" {
    count = 2
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t4g.micro"
  subnet_id     = module.vpc.private_subnet_ids[count.index]
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_ssm_instance_profile.name

  tags = {
    Name = "frontend-private-instance-${count.index + 1}"
  }
}
