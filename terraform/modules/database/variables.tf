variable "vpc_id" {
  description = "The VPC ID."
  type = string
}

variable "private_db_subnet_ids" {
  description = "List of private database subnet IDs."
  type        = list(string)
}

variable "db_sg_id" {
  description = "Security group ID for Aurora."
  type = string
}

variable "redis_sg_id" {
  description = "Security group ID for Redis."
  type = string
}

variable "kms_key_arn" {
  description = "KMS Key ARN for encryption."
  type = string
}

variable "project_name" {
  description = "Project name."
  type = string
}

variable "environment" {
  description = "Environment name."
  type = string
}

variable "db_password" {
  description = "Master database password."
  type = string
  sensitive   = true
}

variable "redis_auth_token" {
  description = "Auth token for Redis."
  type = string
  sensitive   = true
}
