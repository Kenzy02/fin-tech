variable "vpc_id" {
  description = "The VPC ID."
  type = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB."
  type = list(string)
}

variable "private_app_subnet_ids" {
  description = "List of private application subnet IDs for ECS tasks."
  type = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID for the ALB."
  type = string
}

variable "ecs_tasks_sg_id" {
  description = "Security group ID for ECS tasks."
  type = string
}

variable "execution_role_arn" {
  description = "ARN of the ECS Task Execution Role."
  type = string
}

variable "task_role_arn" {
  description = "ARN of the ECS Task Role."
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

variable "container_image" {
  description = "Docker image to use for the container."
  type = string
  default     = "nginx:latest" # Placeholder, user will push their own to ECR
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080
}
