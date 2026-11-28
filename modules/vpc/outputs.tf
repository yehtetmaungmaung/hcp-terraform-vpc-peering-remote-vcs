# modules/vpc/outputs.tf
output "vpc_id" {
  value = aws_vpc.this.id
}

output "vpc_cidr" {
  value = aws_vpc.this.cidr_block
}

output "private_route_table_ids" {
  value = aws_route_table.private[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}