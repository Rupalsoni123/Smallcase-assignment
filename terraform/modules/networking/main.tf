# VPC Resource
resource "aws_vpc" "smallcase_vpc" {
  cidr_block           = var.network_config.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.environment}-vpc-main"
    Environment = var.environment
  }
}

# Public Subnets
resource "aws_subnet" "smallcase_public_subnet" {
  for_each = { for idx, az in var.network_config.availability_zones : az => {
    cidr_block = var.network_config.public_subnet_cidrs[idx]
    az         = az
    index      = idx
  } }

  vpc_id                  = aws_vpc.smallcase_vpc.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.environment}-subnet-public-${each.key}"
    Environment = var.environment
    Type        = "public"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "smallcase_igw" {
  vpc_id = aws_vpc.smallcase_vpc.id

  tags = {
    Name        = "${var.environment}-igw-main"
    Environment = var.environment
  }
}

# Route Table for Public Subnets
resource "aws_route_table" "smallcase_public_rt" {
  vpc_id = aws_vpc.smallcase_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.smallcase_igw.id
  }

  tags = {
    Name        = "${var.environment}-rt-public"
    Environment = var.environment
    Type        = "public"
  }
}

# Route Table Associations for Public Subnets
resource "aws_route_table_association" "smallcase_public_rta" {
  for_each = aws_subnet.smallcase_public_subnet

  subnet_id      = each.value.id
  route_table_id = aws_route_table.smallcase_public_rt.id
}
