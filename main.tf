terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

#-----------------------------------------------
# 1. Official Ubuntu AMI
#-----------------------------------------------
data "aws_ami" "ubuntu_2204" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#-----------------------------------------------
# 2. default VPC
#-----------------------------------------------
data "aws_vpc" "default" {
  default = true
}

#-----------------------------------------------
# 3. default subnets
#-----------------------------------------------
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

#-----------------------------------------------
# 4. Security Group
#-----------------------------------------------
resource "aws_security_group" "sg_web" {
  name        = "tf-sg-ec2-eip"
  description = "Security group for EC2 instance with EIP"
  vpc_id      = data.aws_vpc.default.id

  # Allow SSH from specified CIDR
  ingress {
    description = "SSH from specified CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tf-sg-ec2-eip"
  }
}

#-----------------------------------------------
# 5. Key pair
#-----------------------------------------------
resource "aws_key_pair" "terraform_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

#-----------------------------------------------
# 6. EC2 Instance
#-----------------------------------------------
resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.ubuntu_2204.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.sg_web.id]

  key_name = aws_key_pair.terraform_key.key_name

  tags = {
    Name = var.instance_name
  }
}

#-----------------------------------------------
# 7. Elastic IP
#-----------------------------------------------
resource "aws_eip" "static_ip" {
  domain = "vpc"

  tags = {
    Name = "tf-eip-kevin"
  }
}

#-----------------------------------------------
# 8. Associate EIP with EC2 Instance
#-----------------------------------------------
resource "aws_eip_association" "eip_assoc" {
  instance_id   = aws_instance.ec2.id
  allocation_id = aws_eip.static_ip.id
}
