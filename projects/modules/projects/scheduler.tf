resource "kubernetes_cron_job_v1" "scheduler" {
  count = var.scheduler_enabled ? 1 : 0

  metadata {
    name = "${var.project_name}-scheduler"
    namespace = "default-scheduler"
  }

  spec {
    concurrency_policy            = "Replace"
    failed_jobs_history_limit     = 5
    schedule                      = "* * * * *"
    timezone                      = "Etc/UTC"
    starting_deadline_seconds     = 10
    successful_jobs_history_limit = 10
    job_template {
      metadata {}
      spec {
        backoff_limit              = 2
        ttl_seconds_after_finished = 10
        template {
          metadata {}
          spec {
            toleration {
              key = "app-group"
              operator = "Equal"
              value = "scheduler"
              effect = "NoSchedule"
            }
            container {
              name    = "scheduler"
              image   = local.container_image
              command = ["php", "artisan", "schedule:run"]
            }
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [spec.0.job_template.0.spec.0.template.0.spec.0.container.0.image]
  }
}
