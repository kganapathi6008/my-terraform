data "terraform_remote_state" "acceptor" {
  backend   = "s3"
  config    = {
    bucket  = var.remote_state_bucket
    key     = var.acceptor_remote_state_key
    region  = var.remote_state_bucket_region
  }
}

data "aws_vpc" "acceptor" {
  id = data.terraform_remote_state.acceptor.outputs.vpc_id
}

data "aws_route_tables" "acceptor" {
  vpc_id = data.aws_vpc.acceptor.id
}

data "aws_security_groups" "acceptor" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.acceptor.id]
  }
}

resource "aws_security_group_rule" "acceptor_ingress" {
  count                    = length(data.aws_security_groups.acceptor.ids)
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = tolist(data.aws_security_groups.acceptor.ids)[count.index]
  cidr_blocks              = [data.aws_vpc.requestor.cidr_block]
}
