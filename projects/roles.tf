data "aws_caller_identity" "current" {}

locals {
  builder_inline_policy = jsonencode({
    "Version" = "2012-10-17",
    "Statement" = [
      {
        "Action" = [
          "logs:PutLogEvents",
          "logs:GetLogEvents",
          "logs:CreateLogStream",
          "logs:CreateLogGroup"
        ],
        "Effect" = "Allow",
        "Resource" = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:*"
      },
      {
        "Action" = [
          "ecr:GetAuthorizationToken",
        ],
        "Effect" = "Allow",
        "Resource" = "*"
      },
      {
        "Action" = [
          "ecr:CompleteLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:InitiateLayerUpload",
          "ecr:BatchCheckLayerAvailability",
          "ecr:PutImage"
        ],
        "Effect" = "Allow",
        "Resource" = [for r in var.ecr_base_images : "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.environment}-${r}"]
      }
    ]
  })
  github_script_inline_policy = jsonencode({
    "Version" = "2012-10-17",
    "Statement" = [
      {
        "Action" = [
          "ecr:GetAuthorizationToken",
        ],
        "Effect" = "Allow",
        "Resource" = "*"
      },
      {
        "Action" = [
          "eks:DescribeCluster",
        ],
        "Effect" = "Allow",
        "Resource" = "*"
      }
    ]
  })
}

resource "aws_iam_role" "image_builder_role" {
  name                  = "${title(var.environment)}GithubImageBuilderRole"
  max_session_duration  = 3600 #in seconds

  assume_role_policy    = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" = "Allow",
        "Principal" = {
          "Federated" = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.github_oidc_domain}"
        },
        "Action" = "sts:AssumeRoleWithWebIdentity",
        "Condition" = {
          "StringEquals" = {
            # "token.actions.githubusercontent.com:aud" = "sts.${data.aws_partition.current.dns_suffix}"
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          },
          "StringLike" = {
            "token.actions.githubusercontent.com:sub" = [for r in var.github_builder_repos : "repo:${r}:*"]
          }
        }
      },
    ]
  })

  inline_policy {
    name    = "${title(var.environment)}GithubImageBuilderPolicy"
    policy  = local.builder_inline_policy
  }
}

resource "aws_iam_role" "manage_script_repos" {
  name                  = "${title(var.environment)}GithubScriptRole"
  max_session_duration  = 3600 #in seconds

  assume_role_policy    = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" = "Allow",
        "Principal" = {
          "Federated" = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.github_oidc_domain}"
        },
        "Action" = "sts:AssumeRoleWithWebIdentity",
        "Condition" = {
          "StringEquals" = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          },
          "StringLike" = {
            "token.actions.githubusercontent.com:sub" = [for r in var.manage_script_repos : "repo:${r}:*"]
          }
        }
      },
    ]
  })

  inline_policy {
    name    = "${title(var.environment)}GithubScriptPolicy"
    policy  = local.github_script_inline_policy
  }
}

resource "aws_iam_role" "deployer_role" {
  for_each = tomap(var.projects)

  name                  = join("", [title(var.environment), replace(title(each.key),"-",""), "GithubDeployerRole"])
  max_session_duration  = 3600 #in seconds

  assume_role_policy    = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        "Effect" = "Allow",
        "Principal" = {
          "Federated" = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.github_oidc_domain}"
        },
        "Action" = "sts:AssumeRoleWithWebIdentity",
        "Condition" = {
          "StringEquals" = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          },
          "StringLike" = {
            "token.actions.githubusercontent.com:sub" = "repo:itccompliance/${each.value.repo}:*"
          }
        }
      },
    ]
  })

  inline_policy {
    name    = join("", [title(var.environment), replace(title(each.key),"-",""), "GithubDeployerPolicy"])
    policy  = jsonencode({
      "Version" = "2012-10-17",
      "Statement" = [
        {
          "Action" = [
            "logs:PutLogEvents",
            "logs:GetLogEvents",
            "logs:CreateLogStream",
            "logs:CreateLogGroup"
          ],
          "Effect" = "Allow",
          "Resource" = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:*"
        },
        {
          "Action" = [
            "ecr:GetAuthorizationToken",
          ],
          "Effect" = "Allow",
          "Resource" = "*"
        },
        {
          "Action" = [
            "secretsmanager:GetSecretValue",
          ],
          "Effect" = "Allow",
          "Resource" = [
            "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:npmrc-*",
            "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:${var.environment}/${each.value.repo}-*",
          ]
        },
        {
          "Action" = [
            "eks:DescribeCluster",
          ],
          "Effect" = "Allow",
          "Resource" = "arn:aws:eks:${var.aws_region}:${data.aws_caller_identity.current.account_id}:cluster/${data.aws_eks_cluster_auth.cluster.name}"
        },
        {
          "Action" = [
            "ecr:GetDownloadUrlForLayer",
            "ecr:BatchGetImage",
          ],
          "Effect" = "Allow",
          "Resource" = [for r in var.ecr_base_images : "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.environment}-${r}"]
        },
        {
          "Action" = [
            "ecr:CompleteLayerUpload",
            "ecr:UploadLayerPart",
            "ecr:InitiateLayerUpload",
            "ecr:BatchCheckLayerAvailability",
            "ecr:PutImage"
          ],
          "Effect" = "Allow",
          "Resource" = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.environment}-${each.value.image}"
        }
      ]
    })
  }
}

resource "aws_eks_access_entry" "eks-identity-mapping" {
  depends_on = [
    aws_iam_role.deployer_role
  ]

  for_each = aws_iam_role.deployer_role

  cluster_name      = data.aws_eks_cluster_auth.cluster.name
  kubernetes_groups = []
  principal_arn     = each.value.arn
  type              = "STANDARD"
}

resource "aws_eks_access_policy_association" "eks-identity-mapping" {
  depends_on = [
    aws_iam_role.deployer_role,
    aws_eks_access_entry.eks-identity-mapping
  ]

  for_each = aws_iam_role.deployer_role

  cluster_name  = data.aws_eks_cluster_auth.cluster.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
  principal_arn = each.value.arn

  access_scope {
    type       = "namespace"
    namespaces = ["default"]
  }
}

resource "aws_eks_access_entry" "eks-identity-mapping-script" {
  depends_on = [
    aws_iam_role.manage_script_repos
  ]

  cluster_name      = data.aws_eks_cluster_auth.cluster.name
  kubernetes_groups = []
  principal_arn     = aws_iam_role.manage_script_repos.arn
  type              = "STANDARD"
}

resource "aws_eks_access_policy_association" "eks-identity-mapping-script" {
  depends_on = [
    aws_iam_role.manage_script_repos,
    aws_eks_access_entry.eks-identity-mapping-script
  ]
  cluster_name  = data.aws_eks_cluster_auth.cluster.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
  principal_arn = aws_iam_role.manage_script_repos.arn

  access_scope {
    type       = "namespace"
    namespaces = ["default"]
  }
}
