locals {
  sqs_queues = flatten([for p in var.projects: p.sqs])
}

resource "aws_sqs_queue" "terraform_queue" {
  depends_on = [aws_sqs_queue.terraform_queue_deadletter]

  for_each = toset(local.sqs_queues)

  name                      = each.value
  delay_seconds             = 0
  max_message_size          = 256000
  message_retention_seconds = 86400
  receive_wait_time_seconds = 0
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.terraform_queue_deadletter[each.key].arn
    maxReceiveCount     = 4
  })

  tags = {
    Environment = var.environment
  }
}

resource "aws_sqs_queue" "terraform_queue_deadletter" {
  for_each = toset(local.sqs_queues)

  name                      = "${each.value}-dlq"
  tags = {
    Environment = var.environment
  }
}
