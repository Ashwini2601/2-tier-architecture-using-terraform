# 2-Tier Architecture Deployment Using Terraform
## Project Overview

This project demonstrates deployment of a 2-Tier Architecture on AWS using Terraform.

Whenever you run Terraform commands, it automatically provisions:

1. Web/Application Tier – Public EC2 instance (App Server)

2. Database Tier – Private EC2 instance (DB Server)

3. Network components – VPC, Subnets, Security Groups, Internet Gateway, Route Table

## Architecture Diagram

![Architecture](images/architecture.gif)


## Steps:
### Step 1: Repository Setup

1. Create a new repository and folder for the project.

2. Create the following three files inside the folder:

     1. main.tf → Terraform resources (VPC, Subnets, EC2, Security Groups, IGW)
     2. variables.tf → Input variables

     3. output.tf → Outputs (App Server Public IP, DB Server Private IP)

     
#### main.tf
```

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

```
#### variable.tf
```
variable "region" {
  default = "ap-northeast-2"
}

variable "az1" {
  default = "ap-northeast-2a"
}

variable "az2" {
  default = "ap-northeast-2c"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "private_cidr" {
  default = "10.0.0.0/20"
}

variable "public_cidr" {
  default = "10.0.16.0/20"
}

variable "project_name" {
  default = "FCT"
}

variable "igw_cidr" {
  default = "0.0.0.0/0"
}

variable "ami" {
  default = "ami-04fcc2023d6e37430"
}

variable "instance_type" {
  default = "t2.micro"
}

variable "key" {
  default = "seoul"
}

```
#### output.tf
```
print app-server ip

output "public-ip" {
  value = aws_instance.public-server.public_ip
}

print db Server ip

output "private-ip" {
  value = aws_instance.private-server.private_ip
}

```
### Step 2:Terraform Commands

Run the following commands in sequence:
```
1. terraform init
2. terraform plan
3. terraform apply --auto-approve
4. terraform destroy (Optional) Destroy infrastructure

```
### Step 3: Verify Infrastructure on AWS Console

After successful execution of terraform apply, verify the created resources in the AWS Console.

Verify the following:

1. EC2 Instances

*  Public EC2 (App Server) → Has Public IP
*  Private EC2 (DB Server) → No Public IP

![Architecture](images/img1.png)


2. VPC

*  Custom VPC is created with the defined CIDR block.

![Architecture](images/img2.png)


2. Subnets

*  Public Subnet created in ap-northeast-2c
*   Private Subnet created in ap-northeast-2a

![Architecture](images/img3.png)

3. Internet Gateway

* IGW attached to the VPC.

![Architecture](images/img5.png)


4. Route Table

*  Route 0.0.0.0/0 pointing to Internet Gateway.
*  Associated with Public Subnet.

![Architecture](images/img4.png)

### Step 4: Verify Terraform Outputs

Run the following command to get the EC2 IP addresses:
```
terraform output
```
Expected Output:

* public-ip  = <Public_EC2_IP>
* private-ip = <Private_EC2_IP>


![Architecture](images/img6.png)

### Conclusion

This project demonstrates a basic **2-Tier AWS architecture using Terraform**, enabling automated, secure, and scalable infrastructure deployment.
