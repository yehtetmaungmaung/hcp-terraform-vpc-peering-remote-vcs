terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
}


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

resource "aws_instance" "public-instance-01" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t4g.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.frontend-pub-sg-01.id]
  iam_instance_profile   = "EC2-SSM"

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y httpd
              systemctl enable httpd
              systemctl start httpd

              # Create multi-line index page
              cat << 'HTML_EOF' > /var/www/html/index.html
              <!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01//EN" "http://www.w3.org/TR/html4/strict.dtd">
              <html>
              <head>
              <title>Frontend</title>
              </head>
              <body>
              <h1>Frontend Public Instance</h1>
              </body>
              </html>
              HTML_EOF

              EOF

  tags = {
    Name = "public-instance-01"
  }
}

resource "aws_security_group" "frontend-pub-sg-01" {
  name        = "frontend-pub-sg-01"
  description = "Allow HTTP and SSH traffic"
  vpc_id      = var.vpc_id
}

resource "aws_security_group_rule" "allow_ssh" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["101.127.111.211/32"]
  security_group_id = aws_security_group.frontend-pub-sg-01.id
}

resource "aws_security_group_rule" "allow_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["101.127.111.211/32"]
  security_group_id = aws_security_group.frontend-pub-sg-01.id
}

resource "aws_security_group_rule" "allow_all_outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.frontend-pub-sg-01.id
}