# ==============================================================================
# Root Outputs
# ==============================================================================
# These outputs expose the attributes returned by our custom VPC module
# to the local terminal command line after a successful 'terraform apply'.
# They are vital for viewing deployment details or linking downstream pipelines.

output "vpc_id" {
  description = "The ID of the VPC created by the VPC module."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "The CIDR block of the VPC created by the VPC module."
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "The list of IDs of public subnets created by the VPC module."
  value       = module.vpc.public_subnet_ids
}
