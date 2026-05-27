# Modular AWS VPC Infrastructure with Terraform

Welcome to this beginner-friendly, modular Terraform project! This repository contains a production-ready folder structure designed to build an isolated Virtual Private Cloud (VPC) in AWS. It is structured specifically for developers with approximately 6 months of Terraform experience, ensuring clarity, readability, and modular design basics without overcomplicating things.

By default, this repository is pre-configured to deploy in the **AWS region `ap-south-1` (Mumbai)**.

---

## 📂 Directory Layout

A standard, reusable module layout is used here. A dedicated reusable component is placed inside `modules/vpc/`, while the root directory consumes and passes values down to it.

```text
cdec-terraform/
├── modules/
│   └── vpc/
│       ├── main.tf        # 🏗️ Core resource definitions (VPC, Subnets, Route Table, IGW)
│       ├── variables.tf   # 📥 Input variable declarations for the VPC module
│       └── outputs.tf     # 📤 Outputs exposed by the VPC module
├── main.tf                # 🏁 Root configuration (Orchestrator, Provider & Module Call)
├── variables.tf           # 📥 Root-level input variable declarations
├── outputs.tf             # 📤 Root-level outputs (Outputs values to your terminal)
├── terraform.tfvars       # ⚙️ Real environment configurations (ap-south-1)
└── README.md              # 📖 This educational guide
```

---

## 🔍 Understanding the Core Resources (The "Why")

When starting with cloud infrastructure, understanding the *purpose* of each network block is critical. Here is a breakdown of why we use each resource in our custom VPC module:

```mermaid
graph TD
    subgraph AWS Cloud [AWS Cloud - ap-south-1]
        VPC[Virtual Private Cloud VPC - 10.0.0.0/16]
        IGW[Internet Gateway IGW]
        RT[Public Route Table - Default Route to IGW]
        
        subgraph Subnets [Public Subnets]
            Subnet1[Subnet 1 - ap-south-1a: 10.0.1.0/24]
            Subnet2[Subnet 2 - ap-south-1b: 10.0.2.0/24]
        end
    end

    VPC --> Subnets
    VPC --> IGW
    RT -->|Route 0.0.0.0/0| IGW
    RT -->|Associated with| Subnet1
    RT -->|Associated with| Subnet2
```

### 1. Virtual Private Cloud (VPC)
* **What is it?** A logical, isolated virtual network space in your AWS account.
* **Why use it?** It gives you complete control over your virtual networking environment, including selection of IP address ranges, creation of subnets, and configuration of route tables and network gateways. It forms the base boundary of your infrastructure.

### 2. Public Subnets
* **What is it?** Smaller segments of your VPC's overall IP range distributed into specific physical data centers (called Availability Zones or AZs). 
* **Why use it?** Subnets allow you to group related resources together. We make these subnets **public** by enabling `map_public_ip_on_launch = true`. Any EC2 instances launched inside these subnets will automatically receive a public IP address so they can be reached over the internet (useful for web servers, load balancers, etc.). We distribute them across multiple AZs to ensure high availability.

### 3. Internet Gateway (IGW)
* **What is it?** A VPC component that acts as a bridge between your VPC and the public internet.
* **Why use it?** By default, a VPC is entirely private and isolated. An IGW provides a target in your VPC route tables for internet-bound traffic, allowing resources inside public subnets to connect to the internet, and enabling external users to reach your public resources.

### 4. Public Route Table
* **What is it?** A list of routing rules (called routes) that determine where network traffic is directed.
* **Why use it?** We create a custom Route Table containing a default route (`0.0.0.0/0`) that points to our Internet Gateway. This route tells the network: *"If traffic is destined for any external IP address on the internet, send it out through the Internet Gateway."*

### 5. Route Table Associations
* **What is it?** A binding link that connects a Subnet to a specific Route Table.
* **Why use it?** By default, new subnets are associated with the VPC's "Main Route Table", which does not allow internet traffic. We must explicitly associate our public subnets with our custom Public Route Table to grant them internet routing.

---

## 🔄 How the Module Works (The "How")

### 1. Variables Flow (Input)
In a modular setup, variables flow from the user down into the module.
* The user defines values in `terraform.tfvars`.
* These values fill the variable placeholders declared in the root `variables.tf`.
* In `main.tf`, the `module "vpc"` block instantiates the module and maps the root variables to the module inputs:
  ```hcl
  module "vpc" {
    source     = "./modules/vpc"
    vpc_cidr   = var.vpc_cidr   # Passing root var.vpc_cidr into the module
    # ...
  }
  ```
* The module uses those values inside `modules/vpc/main.tf` to build the infrastructure.

### 2. Outputs Flow (Output)
Once resources are created, data flows back up so you can see it.
* The module declares what data to expose in `modules/vpc/outputs.tf`.
* The root configuration fetches these values and exposes them to the console in `outputs.tf`:
  ```hcl
  output "vpc_id" {
    value = module.vpc.vpc_id   # Accesses the output from the module block
  }
  ```

---

## 🛠️ Running the Terraform Commands

Follow these steps to initialize, validate, plan, and deploy your infrastructure.

### 📋 Prerequisites
1. Ensure the **AWS CLI** is installed and configured with appropriate permissions (`aws configure`).
2. Verify **Terraform** is installed on your local machine.

### 🚀 Step-by-Step Execution

#### Step 1: Initialize the Directory
This command downloads the necessary AWS provider plugins and initializes the module connections.
```powershell
terraform init
```

#### Step 2: Validate the Syntax
Always check for syntactic correctness, formatting, and validate your configuration before planning.
```powershell
terraform validate
```

#### Step 3: View the Execution Plan
Generates a speculative plan showing what AWS resources will be created, modified, or destroyed. It is a dry-run check.
```powershell
terraform plan
```
*Take a close look at the output. You should see `5 resources to add` (1 VPC, 2 Subnets, 1 IGW, 1 Route Table, and route associations).*

#### Step 4: Apply the Infrastructure
Builds the actual infrastructure in your AWS account. You will be prompted to type `yes` to confirm.
```powershell
terraform apply
```
*Upon completion, the terminal will print your root outputs (`vpc_id`, `vpc_cidr`, `public_subnet_ids`).*

#### Step 5: Clean Up (Destroy)
When you are done learning and want to avoid incurring AWS costs, tear down all resources created by this configuration:
```powershell
terraform destroy
```

---

## 🏆 Terraform Best Practices for Beginners

As you progress past 6 months of experience, keep these professional practices in mind:
1. **Always Use Variables**: Never hardcode values like IP addresses, regions, or tags directly in `main.tf`. Use `variables.tf` and supply environments-specific values using `.tfvars` files.
2. **Modularize Early**: Keep your root directory clean. House reusable infrastructure blocks (like VPCs, DBs, and VMs) in a `modules/` directory.
3. **Always Tag Resources**: Tagging is vital in the real world for cost allocation, filtering, and identifying resource owners. Always tag resources with `Name`, `Environment`, and `ManagedBy = "Terraform"`.
4. **Inspect Plans Thoroughly**: Never run `terraform apply` without checking the `terraform plan` output first to prevent accidental destructions of databases or volumes.
