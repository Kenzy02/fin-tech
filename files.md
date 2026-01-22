# Project File Structure

This document provides a comprehensive overview of the files within the FinTech Global Platform project and their specific roles in the infrastructure.

---

## 🏗️ Terraform Infrastructure
The infrastructure is organized into a modular structure for better maintainability and reusability.

### Root Configuration
*   **[terraform/main.tf](file:///home/kenzy/cloud-project/terraform/main.tf)**: The entry point of the Terraform project. It orchestrates the entire deployment by calling the standard modules and passing data between them.
*   **[terraform/variables.tf](file:///home/kenzy/cloud-project/terraform/variables.tf)**: Defines global variables such as AWS region, project name, and environment tags.
*   **[terraform/outputs.tf](file:///home/kenzy/cloud-project/terraform/outputs.tf)**: Exposes critical information after deployment, such as the Load Balancer DNS name and ECR repository URL.

### Modules (`terraform/modules/`)
*   **`network/`**:
    *   `main.tf`: Provisions the VPC, Public Subnets (for ALB), Private App Subnets (for ECS), and Private Data Subnets (for RDS/Redis).
    *   `variables.tf`: Inputs for CIDR blocks and availability zones.
    *   `outputs.tf`: Exports VPC and subnet IDs for use by other modules.
*   **`security/`**:
    *   `main.tf`: Configures IAM Roles for ECS, KMS encryption keys, and Security Groups (firewall rules) for the entire platform.
    *   `variables.tf`: Inputs for VPC ID and naming.
    *   `outputs.tf`: Exports IAM ARNs and Security Group IDs.
*   **`database/`**:
    *   `main.tf`: Provisions the Aurora PostgreSQL cluster, ElastiCache Redis replication group, and DynamoDB sessions table.
    *   `variables.tf`: Database credentials and subnet configurations.
    *   `outputs.tf`: Exports database endpoints.
*   **`compute/`**:
    *   `main.tf`: Sets up the ECR repository, ECS Cluster, Fargate Service, Task Definitions, and the Application Load Balancer (ALB).
    *   `variables.tf`: Image configuration and port settings.
    *   `outputs.tf`: ALB DNS name.
*   **`storage/`**:
    *   `main.tf`: Provisions the S3 Data Lake and Logs buckets with lifecycle policies.
*   **`monitoring/`**:
    *   `main.tf`: Configures CloudWatch Alarms for CPU, Memory, and ALB error rates.
*   **`governance/`**:
    *   `main.tf`: Implements AWS CloudTrail for auditing, AWS Config for compliance, and AWS Budgets for cost controls.

---

## 🚀 Application Code (`app/`)
Contains the application logic and deployment instructions.

*   **`src/index.js`**: A Node.js Express application providing a REST API and a `/health` endpoint for monitoring.
*   **`package.json`**: Defines Node.js version requirements, scripts, and dependencies (Express).
*   **`Dockerfile`**: A secure, multi-stage build script that produces a minimal production image running as a non-root user.
*   **`.dockerignore`**: Ensures that local `node_modules` and system logs are not included in the Docker build process.

---

## 📄 Documentation
*   **`documentation.md`**: A simplified implementation guide with a Mermaid-based architecture diagram for non-technical stakeholders.
*   **`project_documentation.md`**: A professional, technical deep-dive into the system architecture and implementation phases.
*   **`files.md`**: (This file) A detailed directory of the codebase.
*   **`capstone-project.md`**: The original project specification and requirements.

---

## ⚙️ Project Management
*   **`.vscode/settings.json`**: Local development configurations for VS Code (if applicable).
*   **`terraform/terraform.tfstate`**: The local state file tracking current infrastructure (hidden from this list, but essential for Terraform).
