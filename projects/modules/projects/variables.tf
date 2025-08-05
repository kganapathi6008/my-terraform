################################################################################
# AWS defaults
################################################################################

variable "environment" {
  description = "Environment"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account id"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "certificate_arn" {
  description = "Ingress certificate arn"
  type        = string
}

variable "security_groups" {
  description = "ALB security group"
  type        = string
}

################################################################################
# Project variables
################################################################################

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "github_repo" {
  description = "Github repository"
  type        = string
}

variable "workers" {
  description = "List of workers"
  type        = list(string)
  default     = []
}

################################################################################
# Ingress
################################################################################

variable "domain_name" {
  description = "Domain name"
  type        = string
}

variable "is_private" {
  description = "Determine if the service should be exposed to www"
  type        = bool
}

################################################################################
# ECR image
################################################################################

variable "ecr_image" {
  description = "ECR image"
  type        = string
}

variable "ecr_image_version" {
  description = "ECR image version"
  type        = string
  default     = "latest"
}

################################################################################
# scaling
################################################################################

variable "hpa_min" {
  description = "Minimum scaling"
  type        = number
}

variable "hpa_max" {
  description = "Maximum scaling"
  type        = number
}

################################################################################
# Resource management
################################################################################

variable "api_container_request_cpu" {
  description = "Size of CPU requested at start"
  type        = string
  default     = "0.5"
}

variable "api_container_request_mem" {
  description = "Size of memory requested at start"
  type        = string
  default     = "128Mi"
}

variable "worker_container_request_cpu" {
  description = "Size of CPU requested at start"
  type        = string
  default     = "0.5"
}

variable "worker_container_request_mem" {
  description = "Size of memory requested at start"
  type        = string
  default     = "128Mi"
}

variable "scheduler_enabled" {
  description = "Run php artisan schedule:work on project"
  type        = bool
  default     = false
}
