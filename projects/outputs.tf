output "access_keys" {
  description = "Access keys for projects"
  value = [for access_key in aws_iam_access_key.projects: {
    id      = access_key.id
    secret  = access_key.secret
    user    = access_key.user
  }]
  sensitive = true
}

output "s3_buckets" {
  description = "Generated S3 buckets"
  value = local.s3_buckets
}

output "sqs_queues" {
  description = "Generated SQS queues"
  value = [for queue in local.sqs_queues: "https://sqs.${var.aws_region}.amazonaws.com/${data.aws_caller_identity.current.account_id}/${queue}"]
}
