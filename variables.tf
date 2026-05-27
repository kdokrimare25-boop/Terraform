# ==============================================================================
# Root Input Variables
# ==============================================================================
# These variables define the configuration options for the root module.
# They are passed down to customize the underlying VPC module.

variable "aws_region" {
  description = "The AWS Region where all resources will be created. We are using ap-south-1 (Mumbai) by default."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC. Defines the overall IP address range."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets inside the VPC."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "availability_zones" {
  description = "A list of Availability Zones inside the target region."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "environment" {
  description = "Name of the environment, used to tag and prefix resources (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"
}
