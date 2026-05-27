# ==============================================================================
# VPC Module Outputs
# ==============================================================================
# These outputs expose values from inside this module to the outside world.
# When other configurations call this module, they can consume these outputs
# (for example, passing a subnet ID to launch an EC2 instance).

output "vpc_id" {
  description = "The ID of the created VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "The CIDR block of the created VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "A list of IDs of the created public subnets."
  value       = aws_subnet.public[*].id
}
