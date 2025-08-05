module "project" {
  for_each = var.projects

  source = "./modules/projects"

  project_name      = each.key
  github_repo       = each.value.repo
  ecr_image         = each.value.image
  ecr_image_version = each.value.image_version
  domain_name       = each.value.host
  hpa_min           = each.value.scaling.min
  hpa_max           = each.value.scaling.max
  is_private        = each.value.is_private
  workers           = each.value.workers
  scheduler_enabled = each.value.scheduler

  aws_account_id    = data.aws_caller_identity.current.account_id
  aws_region        = var.aws_region
  environment       = var.environment
  certificate_arn   = data.terraform_remote_state.infra.outputs.acm_certificate_arn
  security_groups   = data.terraform_remote_state.infra.outputs.alb_security_group_id
}
