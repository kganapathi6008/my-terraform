################################################################################
# Variables for VPC
################################################################################

variable "cidr" {
  type    = string
}

variable "private_subnets" {
  type    = list(string)
}

variable "public_subnets" {
  type    = list(string)
}

variable "azs" {
  type    = list(string)
  default = ["eu-west-2a", "eu-west-2b", "eu-west-2c"]
}

################################################################################
# Variables for EKS module
################################################################################

variable "cluster_name" {
  type = string
}

variable "cluster_version" {
  type    = string
  default = "1.29"
}

################################################################################
# General Variables from root module
################################################################################

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "environment" {
  type = string
}

################################################################################
# CloudWatch
################################################################################

variable "cloudwatch_log_retention_in_days" {
  type    = number
  default = 30
}

################################################################################
# Variables for the RDS Database
################################################################################
variable "databases" {
  description           = "Databases"
  type                  = map(object({
    engine_version      = string
    instance_class      = string
    deletion_protected  = bool
  }))
}

################################################################################
# Variables for the RDS Elasticache
################################################################################
variable "elasticache_node_replicas" {
  description           = "Redis replicas per node"
  type                  = number
}

variable "elasticache_node_type" {
  description           = "Redis node type"
  type                  = string
  default               = "cache.t3.micro"
}

################################################################################
# Variables for the ACM Certificate
################################################################################

variable "domain_name" {
  description = "The fully qualified domain name"
  type        = string
}

################################################################################
# Variables for the ALB ingress controller
################################################################################
variable "allowed_ip_cidr_blocks" {
  type    = list(string)
}
