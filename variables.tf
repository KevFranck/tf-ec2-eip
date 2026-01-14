variable "aws_region" {
  type        = string
  description = "The AWS region to deploy resources in"
  default     = "us-east-1"
}

variable "aws_profile" {
  type        = string
  description = "The AWS CLI profile to use"
  default     = "terraform-dev"
}

variable "instance_type" {
  type        = string
  description = "The type of EC2 instance to create"
  default     = "t2.micro"
}

variable "instance_name" {
  type        = string
  description = "The name tag for the EC2 instance"
  default     = "Terraform-EC2-Instance"
}

# The Public IP in /32 CIDR notation
variable "ssh_cidr" {
  type        = string
  description = "The CIDR block allowed to SSH to the instance"
}

# The key pair name for SSH access
variable "key_name" {
  type        = string
  description = "The name of the existing key pair to use for SSH access"
  default     = "terraform_key_pair"
}

# path to the public key file for SSH access
variable "public_key_path" {
  type        = string
  description = "The path to the public key file for SSH access"
  default     = "~/.ssh/terraform_key_pair.pub"
}
