data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "role_backup" {
  name               = "aws-backup-service-role-${var.aws_region}"
  assume_role_policy = join("", data.aws_iam_policy_document.assume_role.*.json)
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup",
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Backup",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Restore"
  ]
}

resource "aws_backup_vault" "vault" {
  name = "S3Vault"
}

resource "aws_backup_plan" "backup_plan_s3" {
  name = "S3Plan"
  rule {
    rule_name         = "S3BackupRule"
    target_vault_name = aws_backup_vault.vault.name
    schedule          = "cron(30 0 * * ? *)"
    lifecycle {
      cold_storage_after = 30
      delete_after       = 120
    }
  }
}

resource "aws_backup_selection" "selection_default" {
  iam_role_arn = aws_iam_role.role_backup.arn
  name         = "SelectByTags"
  plan_id      = aws_backup_plan.backup_plan_s3.id
  selection_tag {
    type  = "STRINGEQUALS"
    key   = "BackupEnabled"
    value = "true"
  }
}
