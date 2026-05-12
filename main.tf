provider "aws" {
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
  region = var.aws_region
}

# VPC Creation
resource "aws_vpc" "production_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support = true
  tags = {Name = "production_vpc"}
}

# Internet Gateway
resource "aws_internet_gateway" "main_igw" {
  vpc_id = aws_vpc.production_vpc.id
  tags = {Name = "main_igw"}
}

# Public Subnet (DMZ)
resource "aws_subnet" "public_dmz_subnet" {
  vpc_id = aws_vpc.production_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "eu-west-3a"
  map_public_ip_on_launch = true # Automatically assign public IPs to instances
  tags = {Name = "public_dmz_subnet"}
}

# Private Subnet (Backend Zone)
resource "aws_subnet" "private_secure_subnet" {
  vpc_id = aws_vpc.production_vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "eu-west-3a"
  tags = {Name = "private_secure_subnet"}
}

# Route Table for Public Subnet
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.production_vpc.id
  route {
    cidr_block = "0.0.0.0/0" # Route all outbound traffic...
    gateway_id = aws_internet_gateway.main_igw.id # ...through the IGW
  }
  tags = {Name = "public_rt"}
}

# Association of Public Subnet with its Route Table
resource "aws_route_table_association" "public_assoc" {
  subnet_id = aws_subnet.public_dmz_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# (AWS automatically creates a default routing table, all that's left is to name it)
resource "aws_default_route_table" "private_rt" {
  default_route_table_id = aws_vpc.production_vpc.default_route_table_id
  tags = {Name = "private_rt"}
}

# Security Group for the Public Server (Allow SSH and HTTP)
resource "aws_security_group" "public_sg" {
  name = "public_web_sg"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id = aws_vpc.production_vpc.id  
  ingress { # Inbound SSH (Port 22)
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }
  ingress { # Inbound HTTP (Port 80)
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress { # Outbound traffic allowed everywhere
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # All protocols
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {Name = "public_sg"}
}

# Security Group for the Private Server (Total Isolation)
resource "aws_security_group" "private_sg" {
  name = "private_db_sg"
  description = "Allow only traffic coming from the Public SG"
  vpc_id = aws_vpc.production_vpc.id

  ingress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    security_groups = [aws_security_group.public_sg.id] # Allow all traffic from the Public SG
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {Name = "private_sg"}
}