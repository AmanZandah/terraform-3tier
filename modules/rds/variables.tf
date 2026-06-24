variable "project_name" {
  description = "Name prefix applied to database resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "App tier security group ID allowed to reach the database"
  type        = string
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "studentdb"
}

variable "db_username" {
  description = "Master username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Master password (provided via terraform.tfvars, never committed)"
  type        = string
  sensitive   = true
}
