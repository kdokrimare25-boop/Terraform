# ==============================================================================
# Environment Configuration Values (terraform.tfvars)
# ==============================================================================
# This file provides the actual input values for your root variables.
# You can customize these values to change the behavior of your deployment 
# without altering any of your infrastructure-as-code files.

# The AWS region where our infrastructure will reside (Mumbai).
aws_region = "ap-south-1"

# The master IP prefix for the whole VPC network.
vpc_cidr = "10.0.0.0/16"

# Individual sub-net prefixes inside the VPC.
public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

# The Availability Zones inside 'ap-south-1' where public subnets are placed.
# Distributing subnets across multiple AZs ensures high availability.
availability_zones = [
  "ap-south-1a",
  "ap-south-1b"
]

# The tags prefix to identify these resources in your AWS Console.
environment = "learning-vpc"
