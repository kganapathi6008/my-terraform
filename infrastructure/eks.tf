data "aws_partition" "current" {}
data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  partition = data.aws_partition.current.partition
}

module "ebs_csi_irsa_role" {
  source = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"

  role_name             = "${var.environment}-ebs-csi"
  attach_ebs_csi_policy = true

  oidc_providers = {
    ex = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:ebs-csi-controller-sa"]
    }
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.13.0"

  cluster_name                              = var.cluster_name
  cluster_version                           = var.cluster_version
  vpc_id                                    = module.vpc.vpc_id
  subnet_ids                                = module.vpc.private_subnets

  # Required for Karpenter role below
  enable_irsa                               = true

  create_cluster_security_group             = false
  create_node_security_group                = false
  cluster_endpoint_public_access            = true
  cloudwatch_log_group_retention_in_days    = var.cloudwatch_log_retention_in_days

  # To add the current caller identity as an administrator
  enable_cluster_creator_admin_permissions  = true

  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    amazon-cloudwatch-observability = {
      most_recent = true
    }
    aws-ebs-csi-driver = {
      service_account_role_arn = module.ebs_csi_irsa_role.iam_role_arn
      most_recent = true
    }
  }

  eks_managed_node_groups = {
    initial = {
      instance_types                        = ["t3.medium"]
      create_security_group                 = false
      attach_cluster_primary_security_group = true

      min_size                              = 2
      max_size                              = 3
      desired_size                          = 2

      iam_role_additional_policies = {
          ssm_policy       = "arn:${local.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
          cloudwatch_agent = "arn:${local.partition}:iam::aws:policy/CloudWatchAgentServerPolicy"
      }
    }
    scheduler = {
      instance_types                        = ["t3.medium"]
      create_security_group                 = false
      attach_cluster_primary_security_group = true

      min_size                              = 2
      max_size                              = 3
      desired_size                          = 2

      taints = [
        {
          key = "app-group"
          value = "scheduler"
          effect = "NO_SCHEDULE"
        }
      ]
      iam_role_additional_policies = {
          ssm_policy       = "arn:${local.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
          cloudwatch_agent = "arn:${local.partition}:iam::aws:policy/CloudWatchAgentServerPolicy"
      }
    }
  }

  tags = {
    "karpenter.sh/discovery" = var.cluster_name
  }
}
