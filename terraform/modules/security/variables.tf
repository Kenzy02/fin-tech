variable "vpc_id" {
  description = "The VPC ID where security resources will be created."
  type        = string
}

variable "project_name" {
  description = "Project name to be used for naming and tagging."
  type        = string
}

variable "environment" {
  description = "Environment name to be used for tagging."
  type        = string
}

variable "db_password" {
  description = "The database master password."
  type        = string
  sensitive   = true
}

variable "redis_auth_token" {
  description = "The Redis authentication token."
  type        = string
  sensitive   = true
}
