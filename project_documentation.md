# FinTech Global Platform: Technical Project Documentation

## 1. Executive Summary
The FinTech Global Platform is a production-grade, highly available, and secure infrastructure designed to host financial services. Built entirely using Infrastructure as Code (Terraform), it manages **81 resources** across **23 AWS services**, implementing a multi-tier architecture that adheres to the Well-Architected Framework.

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
                NAT["NAT Gateways"]
            end

            subgraph "Private App Subnets (app-tier)"
                ECS["ECS Fargate Service"]
                VPCE["VPC Endpoints (S3, ECR, DynamoDB, Secrets Manager)"]
            end

            subgraph "Private Data Subnets (data-tier)"
                RDS["Aurora PostgreSQL Cluster"]
                Redis["ElastiCache Redis"]
                DDB["DynamoDB (Sessions/Accounts/Trans)"]
            end
        end

        subgraph "Security & Management"
            KMS["KMS: At-Rest Encryption"]
            IAM["IAM Roles: Least Privilege"]
            Secrets["Secrets Manager: Centralized Vault"]
            CW["CloudWatch: Alarms & Dashboard"]
            ECR["ECR: Scanned Images"]
        end

        subgraph "Storage & Governance"
            S3["S3: Data Lake & Access Logs"]
            Config["AWS Config: Continuous Compliance"]
            Trail["CloudTrail: Multi-Region API Audit"]
        end
    end

    Internet((Users)) --> IGW
    IGW --> ALB
    ALB --> ECS
    ECS --> RDS
    ECS --> Redis
    ECS --> DDB
    ECS --> S3
    ECS -.-> VPCE
    ECS -.-> Secrets
```


---

## 3. Implementation Phases

### Phase 1: Foundation & Networking
*   **VPC Design**: Implemented a `10.0.0.0/16` CIDR block with six subnets across two Availability Zones.
*   **VPC Endpoints**: Established PrivateLink connections for S3 (Gateway), DynamoDB (Gateway), ECR (Interface), and Secrets Manager (Interface) to ensure data traffic never leaves the AWS private backbone.
*   **Routing**: Configured multi-AZ NAT Gateways for redundant egress and an Internet Gateway for ALB ingress.

### Phase 2: Security & Identity
*   **Encryption**: Provisioned a Customer Managed Key (CMK) via AWS KMS for transparent data encryption.
*   **Secrets Management**: Integrated AWS Secrets Manager for secure, rotated credential storage for RDS and Redis.
*   **IAM Policy**: Implemented Task Execution and Task Roles with scoped permissions for ECR and CloudWatch.

### Phase 3: Data Layer Provisioning
*   **Aurora PostgreSQL**: Multi-AZ cluster with automated failover.
*   **ElastiCache (Redis)**: Encrypted replication group with mandatory Auth tokens.
*   **DynamoDB**: Three tables (Sessions, Accounts, Transactions) with PITR enabled and auto-scaling.

### Phase 4: Compute & Orchestration
*   **ECS Fargate**: Serverless orchestration with horizontal auto-scaling (Target Tracking: 70% CPU).
*   **ALB**: Application Load Balancer with structured health checks and internal-to-private routing.

### Phase 5: Governance & Observability
*   **Audit & Compliance**: CloudTrail (API Audit) and AWS Config (Compliance Recorder) with a dedicated delivery channel to S3.
*   **Monitoring**: Unified CloudWatch Logs and Alarms for 5xx errors and resource saturation.
*   **Costs**: Multi-threshold AWS Budgets with automated email notifications.

---

## 5. Monthly Cost Estimation
The following table provides a realistic monthly cost projection for the platform in the `us-east-1` region, based on standard production utilization.

| Category | Service | Component Detail | Monthly Est. |
| :--- | :--- | :--- | :--- |
| **Networking** | NAT Gateway | 2 Redundant Instances (730 hrs/mo) | ~$65.70 |
| | ALB | Application Load Balancer | ~$21.50 |
| | VPC Endpoints | 4 Interface Endpoints (PrivateLink) | ~$29.20 |
| **Compute** | ECS Fargate | 3 Tasks (0.5 vCPU / 1GB RAM) | ~$54.00 |
| **Data Layer** | Aurora DB | Multi-AZ Cluster (db.t3.medium) | ~$119.70 |
| | ElastiCache | Redis Instance (cache.t3.micro) | ~$12.40 |
| | DynamoDB | Sessions & Metadata (On-demand) | ~$2.00 |
| **Management** | Governance | KMS, Secrets Manager, Config, Trail | ~$11.50 |
| | Monitoring | CloudWatch Logs & Alarms | ~$10.00 |
| | Storage | S3 Data Lake & Access Logs | ~$6.00 |
| **Total** | | **Estimated Monthly Total** | **~$332.00** |

---

## 6. Verification & Operations
*   **Health Check**: `http://[ALB-DNS]/health` (Returns `{"status":"UP"}`).
*   **API Root**: `http://[ALB-DNS]/` (Returns Platform welcome message).
*   **Logs**: Aggregated in `/ecs/fintech-global-api`.
*   **Cleanup**: One-command decommissioning via `terraform destroy`.

---

> [!IMPORTANT]
> The platform is fully hardened. No database or application server has a public IP address. All administrative access (Secrets Manager, ECR) is strictly conducted over Private VPC Endpoints.
