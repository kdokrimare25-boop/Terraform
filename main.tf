# ==============================================================================
# Root Main Configuration
# ==============================================================================
# This configuration acts as the orchestrator of your infrastructure.
# It sets up the AWS provider and instantiates (calls) the custom VPC module.

# ------------------------------------------------------------------------------
# 1. Terraform & Provider Specification
# ------------------------------------------------------------------------------
# Instructs Terraform which cloud provider we are using and what version
# requirements apply. Best practices recommend pinning provider versions.
terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# The AWS provider is configured using the region variable from root variables.
provider "aws" {
  region = var.aws_region
}

# ------------------------------------------------------------------------------
# 2. Module Instantiation
# ------------------------------------------------------------------------------
# This is where we call our custom, reusable VPC module located in './modules/vpc'.
# We pass the root input variables directly into the module variables.
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones
  environment         = var.environment
}
