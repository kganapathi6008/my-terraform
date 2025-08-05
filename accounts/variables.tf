################################################################################
# Defaults
################################################################################

variable "aws_region" {
  description = "Default AWS region"
  type        = string
  default     = "eu-west-2"
}

################################################################################
# Variables for GitHub
################################################################################

variable "github_oidc_url" {
  description = "Github OIDC url"
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

################################################################################
# Variables for VPC
################################################################################

variable "cidr" {
  type    = string
}

variable "public_subnets" {
  type    = list(string)
}

variable "azs" {
  type    = list(string)
  default = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
}

variable "trusted_subnets" {
  type    = list(string)
  default = []
}
