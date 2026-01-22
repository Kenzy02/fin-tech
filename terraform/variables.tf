variable "aws_region" {
  description = "The AWS region to deploy to."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "The name of the project."
  type        = string
  default     = "fintech-global"
}

variable "environment" {
  description = "The environment for the stack."
  type        = string
  default     = "production"
}

variable "tags" {
  description = "A map of tags to add to all resources."
  type        = map(string)
  default = {
    Project     = "FinTechGlobal"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

variable "db_password" {
  description = "The database master password."
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.db_password) >= 8
    error_message = "The db_password must be at least 8 characters long."
  }
}

variable "redis_auth_token" {
  description = "The Redis authentication token."
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.redis_auth_token) >= 16 && length(var.redis_auth_token) <= 128 && can(regex("^[a-zA-Z0-9!#$%&'()*+,\\-.:;<=>?[\\]^_`{|}~]+$", var.redis_auth_token)) && !can(regex("[@\"/]", var.redis_auth_token))
    error_message = "The redis_auth_token must be 16-128 characters and cannot contain @, \", or /."
  }
}

variable "container_image" {
  description = "The Docker image for the application."
  type        = string
}

variable "container_port" {
  description = "The port the application listens on."
  type        = number
  default     = 8080
}
