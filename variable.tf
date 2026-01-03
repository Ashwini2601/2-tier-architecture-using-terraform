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
