
locals {
  subnets = {
    public_1a = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 1)
      az   = var.availability_zones[0]
      tier = "public"
    }

    public_1b = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 2)
      az   = var.availability_zones[1]
      tier = "public"
    }

    app_1a = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 11)
      az   = var.availability_zones[0]
      tier = "app"
    }

    app_1b = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 12)
      az   = var.availability_zones[1]
      tier = "app"
    }

    db_1a = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 21)
      az   = var.availability_zones[0]
      tier = "database"
    }

    db_1b = {
      cidr = cidrsubnet(var.vpc_cidr, 8, 22)
      az   = var.availability_zones[1]
      tier = "database"
    }
  }

  public_subnets = {
    for key, subnet in local.subnets :
    key => subnet if subnet.tier == "public"
  }

  app_subnets = {
    for key, subnet in local.subnets :
    key => subnet if subnet.tier == "app"
  }

  db_subnets = {
    for key, subnet in local.subnets :
    key => subnet if subnet.tier == "database"
  }
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Six subnets
resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.tier == "public"

  tags = {
    Name = "${var.project_name}-${each.key}"
    Tier = each.value.tier
  }
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# Application private route table
resource "aws_route_table" "app" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-app-private-rt"
  }
}

# Database private route table
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-db-private-rt"
  }
}

# Public subnet associations
resource "aws_route_table_association" "public" {
  for_each = local.public_subnets

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.public.id
}

# Application subnet associations
resource "aws_route_table_association" "app" {
  for_each = local.app_subnets

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.app.id
}

# Database subnet associations
resource "aws_route_table_association" "database" {
  for_each = local.db_subnets

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.database.id
}
