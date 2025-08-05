# resource "aws_cloudwatch_log_group" "rds_mysql" {
#   depends_on        = [aws_rds_cluster.rds_mysql]
#   for_each          = aws_rds_cluster.rds_mysql

#   name              = "/aws/rds/cluster/${each.value.cluster_identifier}/error"
#   retention_in_days = var.cloudwatch_log_retention_in_days
# }

# resource "aws_cloudwatch_log_group" "eks_application" {
#   depends_on        = [module.eks]

#   name              = "/aws/containerinsights/${module.eks.cluster_name}/application"
#   retention_in_days = var.cloudwatch_log_retention_in_days
# }

# resource "aws_cloudwatch_log_group" "eks_dataplane" {
#   depends_on        = [module.eks]

#   name              = "/aws/containerinsights/${module.eks.cluster_name}/dataplane"
#   retention_in_days = var.cloudwatch_log_retention_in_days
# }

# resource "aws_cloudwatch_log_group" "eks_host" {
#   depends_on        = [module.eks]

#   name              = "/aws/containerinsights/${module.eks.cluster_name}/host"
#   retention_in_days = var.cloudwatch_log_retention_in_days
# }

# resource "aws_cloudwatch_log_group" "eks_performance" {
#   depends_on        = [module.eks]

#   name              = "/aws/containerinsights/${module.eks.cluster_name}/performance"
#   retention_in_days = var.cloudwatch_log_retention_in_days
# }
