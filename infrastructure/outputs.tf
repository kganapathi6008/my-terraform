################################################################################
# VPC
################################################################################

output "vpc_id" {
  description = "The ID of the VPC created by the VPC module"
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "List of IDs of private subnets"
  value       = module.vpc.private_subnets
}


################################################################################
# EKS Cluster
################################################################################

output "eks_cluster_id" {
  description = "The endpoint of the EKS cluster"
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "The Amazon Resource Name (ARN) of the cluster"
  value       = module.eks.cluster_arn
}

output "eks_cluster_endpoint" {
  description = "The endpoint of the EKS cluster"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_certificate_authority_data" {
  description = "The endpoint of the EKS cluster"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "oidc_provider" {
  description = "The OpenID Connect identity provider (issuer URL without leading `https://`)"
  value       = module.eks.oidc_provider
}


output "oidc_provider_arn" {
  description = "The ARN of the OIDC Provider if `enable_irsa = true`"
  value       = module.eks.oidc_provider_arn
}

output "cluster_primary_security_group_id" {
  description = "The ID of the attached cluster primary security group"
  value       = module.eks.cluster_primary_security_group_id
}


################################################################################
# RDS Cluster
################################################################################

# output "rds_cluster_ids" {
#   value = [for key, _ in aws_rds_cluster.rds_mysql : key]
# }

# output "rds_cluster_endpoints" {
#   value = {
#     for key, instance in aws_rds_cluster.rds_mysql : key => instance.endpoint
#   }
# }

# output "rds_cluster_reader_endpoints" {
#   value = {
#     for key, instance in aws_rds_cluster.rds_mysql : key => instance.reader_endpoint
#   }
# }

################################################################################
# Elasticache
################################################################################

# output "elasticache_replication_group_ids" {
#   value = aws_elasticache_replication_group.redis.id
# }

# output "elasticache_replication_group_primary_endpoints" {
#   value = aws_elasticache_replication_group.redis.primary_endpoint_address
# }

# output "elasticache_replication_group_reader_endpoints" {
#   value = aws_elasticache_replication_group.redis.reader_endpoint_address
# }

################################################################################
# External DNS
################################################################################

output "externaldns_iam_policy_arn" {
  value = aws_iam_policy.externaldns_iam_policy.arn
}

output "externaldns_iam_role_arn" {
  description = "External DNS IAM Role ARN"
  value = aws_iam_role.externaldns_iam_role.arn
}

# Helm Release Outputs
output "externaldns_helm_metadata" {
  description = "Metadata Block outlining status of the deployed release."
  value = helm_release.external_dns.metadata
}

################################################################################
# ACM Certificate
################################################################################

output "acm_certificate_id" {
  value = aws_acm_certificate.acm_cert.id
}

output "acm_certificate_arn" {
  value = aws_acm_certificate.acm_cert.arn
}

output "acm_certificate_status" {
  value = aws_acm_certificate.acm_cert.status
}

################################################################################
# Output ALB Security Group ID
################################################################################

output "alb_security_group_id" {
  value = aws_security_group.alb_sg.id
}
