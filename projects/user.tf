resource "aws_iam_user" "projects" {
  for_each = var.projects

  name = join("", [title(var.environment), replace(title(each.key),"-","")])

  tags = {
    environment = var.environment
  }
}

resource "aws_iam_access_key" "projects" {
  for_each = aws_iam_user.projects

  user = each.value.name
}

resource "aws_iam_user_policy" "projects" {
  depends_on = [aws_iam_user.projects]

  for_each = var.projects

  name   = join("", [title(var.environment), replace(title(each.key),"-",""), "Policy"])
  user   = join("", [title(var.environment), replace(title(each.key),"-","")])
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Effect = "Allow",
          Action = [
            "logs:GetLogRecord",
          ],
          Resource = ["*"]
        }
      ],
      [
        for queue in each.value.sqs: {
          Effect = "Allow",
          Action = [
            "sqs:SendMessage",
            "sqs:ReceiveMessage",
            "sqs:DeleteMessage",
            "sqs:GetQueueAttributes",
            "sqs:ChangeMessageVisibility",
          ],
          Resource = ["arn:aws:sqs:${var.aws_region}:*:${queue}"]
        }
      ],
      [
        for s3 in each.value.s3: {
          Effect = "Allow",
          Action = [
            "s3:ListBucket",
            "s3:GetObject",
            "s3:GetObjectAcl",
            "s3:PutObject",
            "s3:PutObjectAcl",
            "s3:ReplicateObject",
            "s3:DeleteObject"
          ],
          Resource = [
            "arn:aws:s3:::${s3}",
            "arn:aws:s3:::${s3}/*"
          ]
        }
      ],
    )
  })
}
