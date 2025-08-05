################################################################################
# Variables for terraform state files
################################################################################

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "environment" {
  type = string
}

################################################################################
# S3
################################################################################

variable "s3_versioning_enabled" {
  description = "Enable s3 versioning"
  type        = bool
  default     = false
}

variable "s3_backup_enabled" {
  description = "Adding a tag to s3 buckets to enable for backup"
  type        = bool
  default     = false
}

################################################################################
# Github
################################################################################

variable "github_oidc_domain" {
  description = "Github OIDC Domain"
  type        = string
  default     = "token.actions.githubusercontent.com"
}

variable "github_builder_repos" {
  description = "Github builder image repos"
  type        = list(string)
  default     = [
    "itccompliance/docker-images"
  ]
}

variable "manage_script_repos" {
  description     = "Script repos"
  type            = list(string)
  default         = [
    "itccompliance/aws-terraform",
  ]
}

################################################################################
# Projects
################################################################################

variable "projects" {
  description     = "Project configurations"
  type            = map(object({
    repo          = string
    image         = string
    image_version = string
    host          = string
    scaling       = object({
      min         = number
      max         = number
    })
    is_private    = bool
    scheduler     = bool
    workers       = list(string)
    s3            = list(string)
    sqs           = list(string)
  }))
}

################################################################################
# ECR
################################################################################

variable "ecr_base_images" {
  description     = "Base images"
  type            = list(string)
  default         = [
    "base-php73",
    "base-php73-gs",
    "base-php73-npm14",
    "base-php73-node14-chrome",
    "base-php73-pdf",
    "base-npm14",
  ]
}

variable "base_images_count_number" {
  description = "The number of images to keep in the repository."
  type        = number
}

variable "project_images_count_number" {
  description = "The number of images to keep in the repository."
  type        = number
}

################################################################################
# Infrastructure backend
################################################################################

variable "infrastructure_state_bucket" {
  description = "Bucket where tfstate file is stored for infrastructure"
  type        = string
}

variable "infrastructure_state_key" {
  description = "Bucket where tfstate file is stored for infrastructure"
  type        = string
}

variable "infrastructure_state_bucket_region" {
  description = "Bucket region where infrastructure code is stored"
  type        = string
  default     = "eu-west-2"
}
