output "ubuntu_ami_id" {
  description = "The AMI ID for Ubuntu 20.04 in us-east-1"
  value       = data.aws_ami.ubuntu_2204.id
}

output "ec2_instance_id" {
  description = "The ID of the created EC2 instance"
  value       = aws_instance.ec2.id
}

output "elastic_ip" {
  description = "The Elastic IP address associated with the EC2 instance"
  value       = aws_eip.static_ip.public_ip
}
