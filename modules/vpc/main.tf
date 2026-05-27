# ==============================================================================
# VPC Module - Core Resources
# ==============================================================================
# This file contains the actual AWS resources that define our network.
# It implements a standard public VPC setup with:
# 1. An isolated VPC network
# 2. Public Subnets across multiple Availability Zones
# 3. An Internet Gateway for internet connectivity
# 4. A Route Table with a default route to the Internet Gateway
# 5. Route Table Associations connecting the subnets to our routes

# ------------------------------------------------------------------------------
# 1. Virtual Private Cloud (VPC)
# ------------------------------------------------------------------------------
# The VPC acts as your isolated private network space within the AWS cloud.
# All other resources (subnets, gateways, route tables) will reside inside it.
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true # Required for AWS private DNS resolution
  enable_dns_hostnames = true # Ensures instances in the VPC get public DNS hostnames (vital for public subnets)

  tags = {
    Name        = "${var.environment}-vpc"
    Environment = var.environment
  }
}

# ------------------------------------------------------------------------------
# 2. Public Subnets
# ------------------------------------------------------------------------------
# Subnets are smaller subdivisions of the VPC's IP range. A "public" subnet 
# is one that is configured to map public IP addresses to instances launched inside it
# and has a route to the Internet Gateway.
# We use 'count' to loop through our list of CIDRs, creating one subnet per CIDR.
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true # Automatically assign public IPs to instances launched here

  tags = {
    Name        = "${var.environment}-public-subnet-${count.index + 1}"
    Environment = var.environment
  }
}

# ------------------------------------------------------------------------------
# 3. Internet Gateway (IGW)
# ------------------------------------------------------------------------------
# The Internet Gateway is a redundant, highly available VPC component that allows
# communication between your VPC and the outside internet. Without an IGW,
# no resources in your public subnets can connect to the internet or be reached from it.
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.environment}-igw"
    Environment = var.environment
  }
}

# ------------------------------------------------------------------------------
# 4. Public Route Table
# ------------------------------------------------------------------------------
# A Route Table contains a set of rules (called routes) that determine where network
# traffic from your subnets is directed. This table includes a route that sends all
# outbound traffic (0.0.0.0/0) to the Internet Gateway we created above.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = "${var.environment}-public-rt"
    Environment = var.environment
  }
}

# ------------------------------------------------------------------------------
# 5. Route Table Associations
# ------------------------------------------------------------------------------
# By default, subnets are associated with the VPC's main route table (which blocks
# direct internet access). We must explicitly associate our public subnets with the
# public route table to ensure they use the route pointing to the Internet Gateway.
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
