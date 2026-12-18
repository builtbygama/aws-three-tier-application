
#*** Security Group for Application Load Balncer ***
#=== Start ===
resource "aws_security_group" "external_alb" {
  name   = "${locals.common_tags.Project}-external-alb-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all Outbound Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${locals.common_tags.Project}-alb-sg"
    Environment = locals.common_tags.Environment
  }
}
#--- END ---

#*** Security Group for Internal Application Load Balncer ***
#=== Start ===
resource "aws_security_group" "internal_alb" {
  name   = "${locals.common_tags.Project}-internal-alb-sg"
  description = "Security Group for internal Application Load Balancer"
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP from Frontend"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [ aws_security_group.frontend.id ]
  }

  egress {
    description = "Allow all outbound Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${locals.common_tags.Project}-inetrnal-alb-sg"
  }
}
#--- END ---

#security Group for Bastian
#=== Start ===
resource "aws_security_group" "bastion" {
  name   = "${locals.common_tags.Project}-bastion-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "SSH from Allowed IPs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${locals.common_tags.Project}-bastion-sg"
  }
}
#--- END ---

#Security Group for Frontend EC2 Instance
#=== Start ===
resource "aws_security_group" "frontend_sg" {
  name   = "${locals.common_tags.Project}-frontend-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP from External ALB"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    security_groups = [ aws_security_group.external_alb.id ]
  }

  ingress {
    description = "SSH from Bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_security_group.bastion.id]
  }

  egress {
    description = "Allow all Outbound Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${locals.common_tags.Project}-frontend-sg"
  }
}
#--- END ---

#Security Group for Frontend EC2 Instance
#=== Start ===
resource "aws_security_group" "backend_sg" {
  name   = "${locals.common_tags.Project}-frontend-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "API form Internal ALB"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    security_groups = [ aws_security_group.internal_alb.id ]
  }

  ingress {
    description = "SSH from Bastion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_security_group.bastion.id]
  }

  egress {
    description = "Allow all Outbound Traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${locals.common_tags.Project}-backend-sg"
  }
}
#--- END ---



resource "aws_security_group" "rds" {
  name   = "${locals.common_tags.Project}-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.backend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }

  tags = {
    Name        = "${locals.common_tags.Project}-rds-sg"
  }
}
--- END ---