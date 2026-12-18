resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-VPC"
    }
  )
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-IGW"
    }
  )
}


#=== Public Subnet [Web Tier] === 
#=== Start ===
resource "aws_subnet" "public_subnet" {
  count                   = length(var.availability_zones)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-public-subnet-${count.index + 1}"
    }
  )
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Public-Route-Table"
    }
  )
}

resource "aws_route_table_association" "rta" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public_rt.id
}
#=== END ===



#=== Frontend Private Subnets [App Tier - Frontend]
#=== Start ===
resource "aws_subnet" "frontend_private_subnet" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.frontend_private_subnet_cidr[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Frontend-Private-Subnet-${count.index + 1}"
      Tier = "frontend"
    }
  )
}

resource "aws_route_table" "frontend_private_rt" {
  vpc_id = aws_vpc.main.id
  count  = var.enable_nat_gateway ? length(var.availability_zones) : 0

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.single_nat_gateway ? aws_nat_gateway.main[0].id : aws_nat_gateway.main[count.index].id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Frontend-Private-Route-Table"
      Tier = "frontend"
    }
  )
}

resource "aws_route_table_association" "rta" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = var.enable_nat_gateway ? aws_route_table.frontend_private_rt[count.index].id : null
}
#=== END ===


#=== Backend Private Subnet ===
#=== Start ===
resource "aws_subnet" "backend_private_subnet" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.backend_private_subnet_cidr[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-backend-private-subnet-${count.index + 1}"
      Tier = "backend"
    }
  )
}

resource "aws_route_table" "backend_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.single_nat_gateway ? aws_nat_gateway.main[0].id : aws_nat_gateway.main[count.index].id

  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Backend-Private-Route-Table"
      Tier = "backend"
    }
  )
}

resource "aws_route_table_association" "rta" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.backend_private_subnet[count.index].id
  route_table_id = var.enable_nat_gateway ? aws_route_table.backend_rt[count.index].id : null
}
#=== END ===


#=== Database Private Subnet ===
#=== Start ===
resource "aws_subnet" "database_private_subnet" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.database_private_subnet_cidr[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-database-private-subnet-${count.index + 1}"
    }
  )
}
#--- END ---

#Route Table for Database Subnets (No Internet Access)
#--- Start ---
resource "aws_route_table" "database_rt" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-Database-Private-Route-Table"
      Tier = "database"
    }
  )
}

resource "aws_route_table_association" "database_rta" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.database_private_subnet[count.index].id
  route_table_id = aws_route_table.database_rt.id
}
#=== END ===

