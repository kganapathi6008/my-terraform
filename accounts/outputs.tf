################################################################################
# VPC
################################################################################

output "vpc_id" {
  description = "The ID of the VPC created by the VPC module"
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "List of IDs of private subnets"
  value       = module.vpc.private_subnets
}

output "public_subnets" {
  description = "List of IDs of private subnets"
  value       = module.vpc.public_subnets
}

output "cidr" {
  value       = module.vpc.vpc_cidr_block
}

output "azs" {
  value       = module.vpc.azs
}


################################################################################
# Jumpbox
################################################################################

output "ssh_private_key" {
  value     = tls_private_key.jumpbox_ssh_private_key.private_key_openssh
  sensitive = true
}

output "ssh_key_name" {
  value = aws_key_pair.jumpbox_ssh_key.key_name
}

output "jumpbox_public_ip" {
  value = aws_instance.jumpbox.public_ip
}