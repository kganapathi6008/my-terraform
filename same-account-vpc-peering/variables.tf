# Define variables for the remote state configuration
variable "remote_state_bucket" {
  description = "The S3 bucket containing the Terraform state."
  type        = string
}

variable "requestor_remote_state_key" {
  description = "The key path in the S3 bucket for the requestor VPC's Terraform state."
  type        = string
}

variable "remote_state_bucket_region" {
  description = "Aws bucket region"
  type        = string
  default     = "eu-west-2"
}

variable "acceptor_remote_state_key" {
  description = "The key path in the S3 bucket for the acceptor VPC's Terraform state."
  type        = string
}

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}
