terraform {
  backend "s3" {
    bucket = "terraform-backend-c99-bucket"
    key    = "terraform.tfstate"
    region = "ap-northeast-2"   # remote backend
  }
}

provider "aws" {
  region = var.region
}

# Create a VPC
resource "aws_vpc" "my-vpc" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "${var.project_name}-VPC"   # pass the variable inside the string
  }
}

# Create a private Subnet
resource "aws_instance" "private-server" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private-Subnet.id
  key_name               = var.key
  vpc_security_group_ids = [aws_security_group.my-sg.id]

  tags = {
    Name = "${var.project_name}-private-server"
  }
}
# create a public Subnet
resource "aws_subnet" "public-Subnet" {
  vpc_id                  = aws_vpc.my-vpc.id
  cidr_block              = var.public_cidr
  availability_zone       = var.az2
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project_name}-public-Subnet"
  }
}

# Create a internet gateway
resource "aws_internet_gateway" "my-IGW" {
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    Name = "${var.project_name}-IGW"
  }
}

# Create a default Route Table
resource "aws_default_route_table" "main-RT" {
  default_route_table_id = aws_vpc.my-vpc.default_route_table_id
  tags = {
    Name = "${var.project_name}-main-RT"
  }
}

# add a route in main route table.
resource "aws_route" "aws-route" {
  route_table_id         = aws_default_route_table.main-RT.id
  destination_cidr_block = var.igw_cidr
  gateway_id             = aws_internet_gateway.my-IGW.id
}

# create a Security group.
resource "aws_security_group" "my-sg" {
  vpc_id = aws_vpc.my-vpc.id
  name   = "${var.project_name}-SG"
  description = "allows ssh, http, mysql traffic"

  ingress {
    protocol    = "tcp"
    to_port    = 22
    from_port  = 22
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol    = "tcp"
    to_port    = 80
    from_port  = 80
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol    = "tcp"
    to_port    = 3306
    from_port  = 3306
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol    = -1
    to_port    = 0
    from_port  = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  depends_on = [aws_vpc.my-vpc]   # explicit dependency
}
# Public EC2 (App Server)
resource "aws_instance" "public-server" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public-Subnet.id
  key_name               = var.key
  vpc_security_group_ids = [aws_security_group.my-sg.id]

  tags = {
    Name = "${var.project_name}-public-server"
  }
}
# Private EC2 (DB Server)
resource "aws_instance" "private-server" {
  ami                    = var.ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private-Subnet.id
  key_name               = var.key
  vpc_security_group_ids = [aws_security_group.my-sg.id]

  tags = {
    Name = "${var.project_name}-private-server"
  }
  depends_on = [ aws_security_group.my-sg ]
}

