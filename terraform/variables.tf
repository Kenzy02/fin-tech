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
  default     = {
    Project     = "FinTechGlobal"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
