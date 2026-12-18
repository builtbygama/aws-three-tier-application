#*** Elastic IP for NAT Gateway ***
#--- START ---
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : length(var.availability_zones)) : 0
  domain = "vpc"

  tags = {
    Name = "${local.common_tags.Project}-nat-eip-az-${count.index + 1}"
  }
  depends_on = [
    aws_internet_gateway.igw
  ]
}
#--- END ---


#*** NAT Gateway ***
#--- START ---
resource "aws_nat_gateway" "main" {
  count = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : length(var.availability_zones)) : 0

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public_subnet[count.index].id

  tags = {
    Name = "${local.common_tags.Project}-nat-gateway-az-${count.index + 1}"
  }

  depends_on = [
    aws_internet_gateway.igw
  ]
}
#--- END ---

