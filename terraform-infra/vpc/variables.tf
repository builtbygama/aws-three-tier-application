variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment (Dev, Test, Prod)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "frontend_private_subnet_cidr" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "backend_private_subnet_cidr" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "database_private_subnet_cidr" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability Zones"
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for Private Subnets"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a Single NAT Gateway for all Private Subnets (Cost Optimization)"
  type        = bool
  default     = false
}
