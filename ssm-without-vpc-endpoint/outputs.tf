output "instance_ids" {
  description = "Instance IDs of private instances"
  value       = aws_instance.frontend[*].id
}

output "session_manager_role_arn" {
  description = "ARN of the IAM role for SSM access"
  value       = aws_iam_role.ec2_ssm_role.arn
}

output "session_manager_commands" {
  description = "Commands to start a session with the private instances using SSM"
  value       = "aws ssm start-session --target <instance-id> --region ${var.aws_region}"
}