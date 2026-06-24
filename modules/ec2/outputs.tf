output "web_public_ip" {
  description = "Public IP address of the web tier instance"
  value       = aws_instance.web.public_ip
}

output "web_security_group_id" {
  description = "Web tier security group ID"
  value       = aws_security_group.web.id
}

output "app_private_ip" {
  description = "Private IP address of the app tier instance"
  value       = aws_instance.app.private_ip
}

output "app_security_group_id" {
  description = "App tier security group ID (used by the RDS module)"
  value       = aws_security_group.app.id
}
