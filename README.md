# AWS Secure Three-Tier Architecture with Terraform

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900)
![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC)
![Python](https://img.shields.io/badge/Python-FastAPI-3776AB)
![MySQL](https://img.shields.io/badge/MySQL-RDS-4479A1)
![Security](https://img.shields.io/badge/Security-IAM-green)

## 1. Project Overview

This project demonstrates the design and implementation of a secure, highly available three-tier architecture on AWS using Terraform.

The primary objective is to build a production-oriented cloud infrastructure that separates public access, application processing, and database operations while following AWS security and infrastructure automation principles.

The project focuses on:

- Infrastructure as Code (IaC)
- Network isolation
- High availability
- Identity-based authentication
- Secure instance management
- Modular infrastructure design
- Monitoring and operational troubleshooting
- Cost optimization

The application is built with Python and FastAPI. However, the primary focus of this project is cloud infrastructure rather than application development.

## 2. Architecture

```mermaid
flowchart TD
    U[Users / Internet]

    subgraph AWS["AWS - eu-north-1"]
        subgraph VPC["VPC - 10.20.0.0/16"]
            subgraph Public["Public Subnets - Two AZs"]
                ALB[Application Load Balancer]
            end

            subgraph Private["Private Application Layer"]
                EC2[EC2 - FastAPI / Uvicorn]
            end

            subgraph Database["Private Database Layer"]
                RDS[(RDS MySQL Primary)]
                STANDBY[(RDS MySQL Standby)]
                RDS -. Synchronous Replication .-> STANDBY
            end

            EP[VPC Endpoints]
        end

        S3[Amazon S3]
        SSM[Systems Manager]
        IAM[IAM Roles and Policies]
        SM[Secrets Manager]
        CW[CloudWatch]
    end

    U --> ALB
    ALB --> EC2
    EC2 -->|IAM Authentication / TLS| RDS
    EC2 -.-> EP
    EP -.-> SSM
    IAM -.-> EC2
    S3 -. Application Artifacts .-> EC2
    SM -. Managed Credentials .-> RDS
    EC2 -. Logs .-> CW
```

**AWS Region:** eu-north-1 (Stockholm)

## 3. Request Flow

1. A user sends an HTTP request to the Application Load Balancer.
2. The ALB forwards the request to a healthy EC2 application target.
3. The FastAPI application processes the request.
4. When database access is required, the application generates an IAM database authentication token.
5. The application establishes an encrypted connection to Amazon RDS MySQL.
6. The database returns the requested data.
7. The application returns the response through the ALB.

The application and database layers are not directly exposed to the internet.

## 4. AWS Services

| Service | Purpose |
|---|---|
| Amazon VPC | Network isolation |
| Public Subnets | Public load balancer placement |
| Private Subnets | Protected application and database resources |
| Internet Gateway | Public network connectivity |
| Route Tables | Network traffic routing |
| Application Load Balancer | Request distribution and health checks |
| Amazon EC2 | Application hosting |
| Amazon RDS MySQL | Managed relational database |
| RDS Multi-AZ | Database high availability |
| AWS IAM | Identity and access management |
| AWS Secrets Manager | Managed database credentials |
| AWS Systems Manager | Secure instance administration |
| VPC Endpoints | Private connectivity to AWS services |
| Amazon S3 | Application artifact storage |
| Amazon CloudWatch | Monitoring and logging |
| Terraform | Infrastructure provisioning |

## 5. Network Design

The infrastructure is deployed across two Availability Zones.

| Network | CIDR |
|---|---|
| VPC | 10.20.0.0/16 |
| Public Subnet A | 10.20.0.0/24 |
| Public Subnet B | 10.20.1.0/24 |
| Private Subnet A | 10.20.10.0/24 |
| Private Subnet B | 10.20.11.0/24 |

The network design separates internet-facing resources from internal application and database resources.

Public access is handled through the Application Load Balancer, while EC2 instances and the RDS database remain private.

## 6. Security Architecture

### Network Security

Security Groups control communication between infrastructure layers.

| Source | Destination | Purpose |
|---|---|---|
| Internet | ALB | Public application access |
| ALB Security Group | Application Security Group | Application requests |
| Application Security Group | Database Security Group | MySQL connections on port 3306 |

Security Group references are used to restrict communication between trusted infrastructure components.

### Secure EC2 Administration

AWS Systems Manager Session Manager is used instead of traditional SSH access.

Benefits:

- No public IP requirement for application instances
- No inbound SSH port
- No bastion host
- IAM-controlled administrative access
- Reduced network exposure

VPC interface endpoints provide private connectivity to supported AWS management services.

### IAM Database Authentication

The application uses IAM database authentication instead of storing a permanent database password in the application source code.

The authentication process includes:

- EC2 IAM role
- IAM database connection permissions
- Temporary authentication token
- MySQL IAM authentication user
- TLS-encrypted database connection

The AWS RDS CA certificate bundle is used to support database certificate validation.

### Secrets Management

Amazon RDS manages the master database credentials through AWS Secrets Manager.

IAM permissions restrict access to the required secrets and AWS resources.

### Terraform Security

Sensitive and generated local files are excluded from version control.

These include:

- Terraform state files
- Terraform state backups
- Local variable files
- Terraform provider directories
- Private keys
- Environment files

## 7. High Availability

The architecture uses multiple Availability Zones to reduce dependency on a single data center.

### Application Load Balancer

The ALB provides:

- A centralized application entry point
- Health-based request routing
- Target health monitoring
- Support for application-layer scaling

### Amazon RDS Multi-AZ

The database uses a Multi-AZ deployment with a standby instance in a separate Availability Zone.

This provides:

- Synchronous database replication
- Automatic failover capability
- Improved database availability
- Reduced infrastructure management overhead

The standby database is intended for high availability rather than read scaling.

Application-level redundancy requires healthy application targets across multiple Availability Zones.

## 8. Infrastructure as Code

Terraform is used to provision and manage AWS infrastructure through reusable modules.

The modular design separates infrastructure responsibilities, improves maintainability, and supports future infrastructure changes.

### Repository Structure

```text
aws-three-tier-terraform/
├── application/
├── modules/
│   ├── database/
│   ├── endpoints/
│   ├── iam/
│   ├── load-balancer/
│   ├── network/
│   ├── security/
│   └── ...
├── .gitignore
├── .terraform.lock.hcl
├── global-bundle.pem
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
├── versions.tf
└── README.md
```

### Terraform Design Principles

- Modular infrastructure
- Reusable configurations
- Resource dependency management
- Input variables and outputs
- Consistent resource naming
- Version-controlled infrastructure
- Provider dependency locking

## 9. Deployment Guide

### Prerequisites

- AWS account
- AWS CLI
- Terraform
- Git
- Appropriate AWS IAM permissions

### Clone the Repository

```bash
git clone https://github.com/sadikgok/aws-three-tier-terraform.git

cd aws-three-tier-terraform
```

### Configure AWS Credentials

```bash
aws configure
```

Verify the active AWS identity:

```bash
aws sts get-caller-identity
```

### Initialize Terraform

```bash
terraform init
```

### Validate Configuration

```bash
terraform validate
```

### Review Deployment Plan

Configure the required input variables and application artifacts for your AWS account before deployment.

```bash
terraform plan
```

### Deploy Infrastructure

```bash
terraform apply
```

Review and approve the planned infrastructure changes.

### Retrieve Infrastructure Outputs

```bash
terraform output
```

Additional application deployment and database user initialization may be required before the application becomes operational.

## 10. Application Layer

The application is implemented using:

- Python
- FastAPI
- Uvicorn
- PyMySQL
- Boto3
- Linux systemd

The application runs as a systemd-managed service on Amazon EC2.

A dedicated health endpoint is available for load balancer health checks:

```text
/health
```

The health endpoint allows the load balancer to determine whether the application is available to receive requests.

## 11. Monitoring and Operations

Amazon CloudWatch and AWS Systems Manager support infrastructure monitoring and operational troubleshooting.

Key operational checks include:

- ALB target health
- EC2 instance status
- Application service status
- Application logs
- Database connectivity
- IAM authentication
- Network connectivity

Example application troubleshooting commands:

```bash
sudo systemctl status three-tier-app

sudo journalctl -u three-tier-app -n 100

curl http://localhost:8000/health
```

Session Manager provides administrative access without exposing SSH to the internet.

## 12. Troubleshooting and Lessons Learned

During implementation, several infrastructure and application integration challenges were investigated.

| Challenge | Investigation and Resolution |
|---|---|
| Private EC2 access | Configured Systems Manager, IAM permissions, and VPC endpoints |
| Database authentication | Investigated MySQL authentication plugin compatibility |
| IAM database connectivity | Configured temporary authentication tokens and database permissions |
| Database TLS connection | Configured the RDS CA certificate bundle |
| Application availability | Verified systemd service status and application logs |
| ALB target health | Verified application connectivity and health endpoint responses |

These challenges provided practical experience in troubleshooting across networking, IAM, Linux, application services, and managed databases.

## 13. Cost Considerations

The architecture considers both operational requirements and infrastructure costs.

Important cost factors include:

- EC2 instance usage
- RDS Multi-AZ deployment
- Application Load Balancer
- VPC interface endpoints
- CloudWatch logging
- S3 storage
- Data transfer

Using Session Manager eliminates the need for a dedicated bastion host.

VPC endpoints provide private AWS service connectivity without requiring general internet access for those services.

However, interface endpoints have hourly and data processing charges. Their cost should be evaluated against alternative network designs.

RDS Multi-AZ improves availability but increases database infrastructure costs.

For development and testing environments, infrastructure should be removed when it is no longer required.

## 14. Validation

The project included practical validation of:

- Terraform configuration
- Private EC2 connectivity
- Session Manager access
- IAM database authentication
- RDS MySQL connectivity
- FastAPI application availability
- ALB health checks
- Application access through the ALB DNS endpoint

## 15. Cleanup

To avoid unnecessary AWS charges, destroy the infrastructure when testing is complete.

```bash
terraform plan -destroy

terraform destroy
```

Review the destruction plan carefully before approval.

Verify that any resources created outside Terraform, retained snapshots, and stored application artifacts are also reviewed.

## 16. Future Improvements

Potential improvements for a production deployment include:

- GitHub Actions CI/CD
- Automated application deployments
- Application Auto Scaling validation
- HTTPS with AWS Certificate Manager
- AWS WAF integration
- Remote Terraform state management
- Automated infrastructure security scanning

These improvements are outside the current project scope.

## 17. Skills Demonstrated

- AWS Cloud Architecture
- Terraform Infrastructure as Code
- AWS Networking
- IAM and Cloud Security
- Linux Administration
- High Availability Design
- Database Security
- Infrastructure Automation
- Monitoring and Troubleshooting
- Cloud Cost Optimization

## Author

**Sadık Gök**

AWS Certified Solutions Architect – Associate

Cloud Engineering | DevOps | Infrastructure as Code

GitHub: https://github.com/sadikgok
