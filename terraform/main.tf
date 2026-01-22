terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Note: S3 Backend configuration would go here for production.
  # For now, we will use local state.
  # backend "s3" {
  #   bucket         = "fintech-terraform-state"
  #   key            = "prod/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.tags
  }
}

# --- Infrastructure Modules ---

module "network" {
  source              = "./modules/network"
  vpc_cidr            = "10.0.0.0/16"
  public_subnets      = ["10.0.1.0/24", "10.0.2.0/24"]
  private_app_subnets = ["10.0.11.0/24", "10.0.12.0/24"]
  private_db_subnets  = ["10.0.21.0/24", "10.0.22.0/24"]
  availability_zones  = ["us-east-1a", "us-east-1b"]
  project_name        = var.project_name
  environment         = var.environment
  vpc_endpoints_sg_id = module.security.vpc_endpoints_sg_id
}

module "security" {
  source           = "./modules/security"
  vpc_id           = module.network.vpc_id
  project_name     = var.project_name
  environment      = var.environment
  db_password      = var.db_password
  redis_auth_token = var.redis_auth_token
}

module "database" {
  source                = "./modules/database"
  vpc_id                = module.network.vpc_id
  private_db_subnet_ids = module.network.private_db_subnet_ids
  db_sg_id              = module.security.db_sg_id
  redis_sg_id           = module.security.redis_sg_id
  kms_key_arn           = module.security.kms_key_arn
  project_name          = var.project_name
  environment           = var.environment
  db_password           = var.db_password
  redis_auth_token      = var.redis_auth_token
}

module "compute" {
  source                 = "./modules/compute"
  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = module.network.public_subnet_ids
  private_app_subnet_ids = module.network.private_app_subnet_ids
  alb_sg_id              = module.security.alb_sg_id
  ecs_tasks_sg_id        = module.security.ecs_tasks_sg_id
  execution_role_arn     = module.security.ecs_task_execution_role_arn
  task_role_arn          = module.security.ecs_task_role_arn
  project_name           = var.project_name
  environment            = var.environment
  container_image        = var.container_image
  container_port         = var.container_port
}

module "storage" {
  source            = "./modules/storage"
  project_name      = var.project_name
  environment_lower = lower(var.environment)
  kms_key_arn       = module.security.kms_key_arn
}

module "monitoring" {
  source           = "./modules/monitoring"
  project_name     = var.project_name
  ecs_cluster_name = module.compute.ecs_cluster_name
  ecs_service_name = module.compute.ecs_service_name
  alb_arn_suffix   = module.compute.alb_arn_suffix
}

module "governance" {
  source           = "./modules/governance"
  project_name     = var.project_name
  logs_bucket_name = module.storage.logs_bucket_name
  config_role_arn  = module.security.config_role_arn
}
