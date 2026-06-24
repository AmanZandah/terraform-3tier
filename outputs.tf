output "web_public_ip" {
  description = "Public IP of the web server - open this in your browser"
  value       = module.ec2.web_public_ip
}

output "app_private_ip" {
  description = "Private IP of the app server (should have NO public IP)"
  value       = module.ec2.app_private_ip
}

output "rds_endpoint" {
  description = "Database endpoint (private)"
  value       = module.rds.rds_endpoint
}
