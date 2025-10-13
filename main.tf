# terraform {
#   required_version = ">= 1.5.0"
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = ">= 5.0"
#     }
#   }
# }

# provider "aws" {
#   region = var.aws_region
# }

# ########################
# # Variables
# ########################
# variable "aws_region" {
#   description = "AWS region to deploy into"
#   type        = string
#   default     = "us-east-1"
# }

# variable "instance_type" {
#   description = "EC2 instance type"
#   type        = string
#   default     = "t3.micro"
# }

# ########################
# # Networking
# ########################

# # VPC
# resource "aws_vpc" "main" {
#   cidr_block           = "10.0.0.0/16"
#   enable_dns_support   = true
#   enable_dns_hostnames = true

#   tags = { Name = "hello-vpc" }
# }

# # Public subnet
# resource "aws_subnet" "public" {
#   vpc_id                  = aws_vpc.main.id
#   cidr_block              = "10.0.1.0/24"
#   map_public_ip_on_launch = true
#   availability_zone       = "${var.aws_region}a"

#   tags = { Name = "hello-public-subnet" }
# }

# # Internet Gateway
# resource "aws_internet_gateway" "igw" {
#   vpc_id = aws_vpc.main.id
#   tags   = { Name = "hello-igw" }
# }

# # Route table for public subnet
# resource "aws_route_table" "public" {
#   vpc_id = aws_vpc.main.id
#   tags   = { Name = "hello-public-rt" }
# }

# resource "aws_route" "default_inet" {
#   route_table_id         = aws_route_table.public.id
#   destination_cidr_block = "0.0.0.0/0"
#   gateway_id             = aws_internet_gateway.igw.id
# }

# resource "aws_route_table_association" "public_assoc" {
#   subnet_id      = aws_subnet.public.id
#   route_table_id = aws_route_table.public.id
# }

# ########################
# # Security Group
# ########################

# resource "aws_security_group" "web_sg" {
#   name        = "hello-web-sg"
#   description = "Allow HTTP from anywhere"
#   vpc_id      = aws_vpc.main.id

#   # HTTP
#   ingress {
#     description = "HTTP"
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   # (Optional) SSH for troubleshooting
#   # ingress {
#   #   description = "SSH"
#   #   from_port   = 22
#   #   to_port     = 22
#   #   protocol    = "tcp"
#   #   cidr_blocks = ["0.0.0.0/0"]
#   # }

#   # Egress anywhere
#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = { Name = "hello-web-sg" }
# }

# ########################
# # EC2 Instance
# ########################

# # Latest Amazon Linux 2 AMI (x86_64)
# data "aws_ami" "amzn2" {
#   most_recent = true
#   owners      = ["amazon"]
#   filter {
#     name   = "name"
#     values = ["amzn2-ami-hvm-*-x86_64-gp2"]
#   }
#   filter {
#     name   = "state"
#     values = ["available"]
#   }
# }

# locals {
#   user_data = <<-EOF
#     #!/bin/bash
#     set -euxo pipefail
#     yum update -y
#     yum install -y httpd
#     systemctl enable httpd
#     echo "Hello world" > /var/www/html/index.html
#     systemctl start httpd
#   EOF
# }

# resource "aws_instance" "web" {
#   ami                         = data.aws_ami.amzn2.id
#   instance_type               = var.instance_type
#   subnet_id                   = aws_subnet.public.id
#   vpc_security_group_ids      = [aws_security_group.web_sg.id]
#   associate_public_ip_address = true
#   user_data                   = local.user_data

#   tags = { Name = "hello-web" }
# }

# ########################
# # Outputs
# ########################

# output "instance_public_ip" {
#   value       = aws_instance.web.public_ip
#   description = "Public IP of the web server"
# }

# output "http_url" {
#   value       = "http://${aws_instance.web.public_dns}"
#   description = "Visit this URL to see 'Hello world'"
# }
