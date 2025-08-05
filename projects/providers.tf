data "terraform_remote_state" "infra" {
  backend   = "s3"
  config    = {
    bucket  = var.infrastructure_state_bucket
    key     = var.infrastructure_state_key
    region  = var.infrastructure_state_bucket_region
  }
}

data "aws_eks_cluster_auth" "cluster" {
  name = data.terraform_remote_state.infra.outputs.eks_cluster_id
}

provider "helm" {
  kubernetes {
    host                    = data.terraform_remote_state.infra.outputs.eks_cluster_endpoint
    cluster_ca_certificate  = base64decode(data.terraform_remote_state.infra.outputs.eks_cluster_certificate_authority_data)
    token                   = data.aws_eks_cluster_auth.cluster.token
  }
}

provider "kubernetes" {
  host                    = data.terraform_remote_state.infra.outputs.eks_cluster_endpoint
  cluster_ca_certificate  = base64decode(data.terraform_remote_state.infra.outputs.eks_cluster_certificate_authority_data)
  token                   = data.aws_eks_cluster_auth.cluster.token
}
