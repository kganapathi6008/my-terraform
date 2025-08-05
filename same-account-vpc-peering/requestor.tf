data "terraform_remote_state" "requestor" {
  backend   = "s3"
  config    = {
    bucket  = var.remote_state_bucket
    key     = var.requestor_remote_state_key
    region  = var.remote_state_bucket_region
  }
}

data "aws_vpc" "requestor" {
  id = data.terraform_remote_state.requestor.outputs.vpc_id
}

data "aws_route_tables" "requestor" {
  vpc_id = data.aws_vpc.requestor.id
}

data "aws_security_groups" "requestor" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.requestor.id]
  }
}
