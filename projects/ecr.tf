resource "aws_ecr_repository" "ecr_base_images" {
  for_each  = toset(var.ecr_base_images)
  name      = "${var.environment}-${each.key}"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "base_ecr_lifecycle_policy" {
  for_each   = toset(var.ecr_base_images)
  repository = aws_ecr_repository.ecr_base_images[each.key].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description = "Keep only the last ${var.base_images_count_number} images"
        selection = {
          tagStatus: "any",
          countType = "imageCountMoreThan",
          countNumber = var.base_images_count_number
        },
        "action": {
          "type": "expire"
        }
      }
    ]
  })
}

resource "aws_ecr_repository" "itc_projects" {
  for_each  = tomap(var.projects)
  name      = "${var.environment}-${each.value.image}"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "project_ecr_lifecycle_policy" {
  for_each   = tomap(var.projects)
  repository = aws_ecr_repository.itc_projects[each.key].name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description = "Keep only the last ${var.project_images_count_number} images"
        selection = {
          tagStatus: "any",
          countType = "imageCountMoreThan",
          countNumber = var.project_images_count_number
        },
        "action": {
          "type": "expire"
        }
      }
    ]
  })
}
