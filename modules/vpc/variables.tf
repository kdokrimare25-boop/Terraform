# ==============================================================================
# VPC Module Input Variables
# ==============================================================================
# These variables define the inputs required by our reusable VPC module.
# They allow users of the module to customize the VPC CIDR block, subnets,
# availability zones, and tags without changing the underlying resource code.

variable "vpc_cidr" {
  description = "The CIDR block for the VPC. This defines the IP address range for your entire network."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "A list of CIDR blocks for the public subnets. Each subnet must have a unique block within the VPC's CIDR range."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "availability_zones" {
  description = "A list of Availability Zones in the region where the public subnets will be created."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "environment" {
  description = "The environment name (e.g., dev, staging, prod) used to prefix or tag resources."
  type        = string
  default     = "dev"
}
