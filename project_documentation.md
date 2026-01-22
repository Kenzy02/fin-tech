# FinTech Global Platform: Technical Project Documentation

## 1. Executive Summary
The FinTech Global Platform is a production-grade, highly available, and secure infrastructure designed to host financial services. Built entirely using Infrastructure as Code (Terraform), it implements a multi-tier architecture on AWS, following the Well-Architected Framework principles for security, reliability, and performance efficiency.

---

## 2. System Architecture
The platform is deployed within a custom VPC across multiple Availability Zones to ensure high availability and fault tolerance.

```mermaid
graph TB
    subgraph "AWS Cloud (us-east-1)"
        subgraph "VPC: 10.0.0.0/16"
            IGW["Internet Gateway"]
            
            subgraph "Public Subnets (web-tier)"
                ALB["Application Load Balancer"]
            end

            subgraph "Private App Subnets (app-tier)"
                ECS["ECS Fargate Service"]
                NAT["NAT Gateways"]
            end

            subgraph "Private Data Subnets (data-tier)"
                RDS["Aurora PostgreSQL Cluster"]
                Redis["ElastiCache Redis"]
                DDB["DynamoDB (Global)"]
            end
        end

        subgraph "Security & Management"
            KMS["KMS: At-Rest Encryption"]
            IAM["IAM Roles: Least Privilege"]
            CW["CloudWatch: Logging & Monitoring"]
            ECR["ECR: Private Registry"]
        end
    end

    Internet((Users)) --> IGW
    IGW --> ALB
    ALB --> ECS
    ECS --> RDS
    ECS --> Redis
    ECS --> DDB
    ECS -.-> CW
    ECS -.-> KMS
```

---

## 3. Implementation Phases

### Phase 1: Foundation & Networking
*   **VPC Design**: Implemented a `10.0.0.0/16` CIDR block with six subnets across two Availability Zones (Subnets: 2x Public, 2x Private App, 2x Private Data).
*   **Routing**: Configured Internet Gateway for public ingress and NAT Gateways for secure egress from private subnets.

### Phase 2: Security & Identity
*   **Encryption**: Provisioned a Customer Managed Key (CMK) via AWS KMS for transparent data encryption across RDS, DynamoDB, and ElastiCache.
*   **IAM Policy**: Implemented Task Execution and Task Roles with minimal permissions, scoped specifically to ECR pull actions and CloudWatch logging.
*   **Network Security**: Established a tiered Security Group hierarchy:
    *   **ALB SG**: Inbound 80/443 from CIDR `0.0.0.0/0`.
    *   **ECS Task SG**: Inbound from ALB SG only.
    *   **Data SG**: Inbound from ECS Task SG only.

### Phase 3: Data Layer Provisioning
*   **Aurora PostgreSQL**: Deployed a multi-AZ cluster (v15.15) with automated failover and read-replica support.
*   **ElastiCache (Redis)**: Deployed a replication group with encryption-in-transit (TLS) and auth token enabled.
*   **DynamoDB**: Provisioned a PAY_PER_REQUEST table for session management with point-in-time recovery enabled.

### Phase 4: Compute & Orchestration
*   **ECR Repository**: Created a private repository with image scanning on push.
*   **ECS Fargate**: Configured a serverless cluster. The service uses a task definition with specified CPU/Memory limits and integrates with the Application Load Balancer.
*   **Auto-Scaling**: Implemented Target Tracking scaling policies based on CPU utilization (70% threshold).

### Phase 5: CI/CD & Verification
*   **Dockerization**: Developed a multi-stage Dockerfile based on `node:18-alpine` to minimize image size and attack surface.
*   **Deployment**: Automated image build, tag, and push to ECR, followed by an ECS service update (`force-new-deployment`).

---

## 4. Operational Considerations
*   **Monitoring**: All application and system logs are aggregated in CloudWatch Logs under the `/ecs/fintech-global-api` group.
*   **Scalability**: The infrastructure is designed to scale horizontally via ECS tasks and vertically via RDS instance classes.
*   **Cleanup**: The environment is ephemeral and can be completely decommissioned via `terraform destroy`.

---

> [!IMPORTANT]
> This architecture adheres to the "Public-Private Subnet" pattern. No database or application servers are directly accessible from the public internet, mitigating the risk of unauthorized access.
