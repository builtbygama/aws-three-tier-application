
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Elastic IP for Bastion Host
resource "aws_eip" "bastion" {
  domain = "vpc"
  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Bastian-EIP"
    }
  )
}

resource "aws_instance" "bastian" {
  ami                         = var.ami_id != "" ? var.ami_id : data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id] # Security Group ID(s)
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_instance_profile
  associate_public_ip_address = true
  user_data = templatefile("${path.module}/userdata.sh", {
    project     = locals.common_tags.Project,
    environment = locals.common_tags.Environment
  })
  monitoring    = true
  ebs_optimized = true

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true

  }

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Bastian"
    }
  )
}


resource "aws_eip_association" "bastion" {
  instance_id   = aws_instance.bastion.id
  allocation_id = aws_eip.bastion.id
}
