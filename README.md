# SecureCloud Infrastructure

A production-ready, secure AWS network architecture deployed via Terraform (IaC).

## Architecture Diagram
![Infrastructure Diagram](/diagrams/infrastructure-diagram.svg)




## Core Features
- **Network Isolation:** Public (DMZ) and Private (Secure) subnet segmentation.
- **Traffic Control:** Strict Security Groups (Web/SSH for public, restricted for private).
- **Automation:** 100% Infrastructure as Code with Terraform.

## Quick Start
1. **Configure credentials:** Run `aws configure`.
2. **Setup variables:** `cp terraform.tfvars.example terraform.tfvars` and fill it.
3. **Deploy:** 
   ```bash
   terraform init
   terraform apply