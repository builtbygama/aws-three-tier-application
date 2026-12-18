variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}


variable "allowed_ssh_cidrs" {
  type = list(string)
  description = "List of CIDR blocks allowed to SSH to bastion Host"
  default = [ "0.0.0.0/0" ]
  
}