variable "project_name" {
  description = "Name prefix applied to EC2 resources"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the instances live in"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID for the web tier instance"
  type        = string
}

variable "private_subnet_id" {
  description = "Private subnet ID for the app tier instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "t3.micro"
}
