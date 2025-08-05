locals {
  container_image = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.amazonaws.com/${var.environment}-${var.ecr_image}:${var.ecr_image_version}"
}

resource "kubernetes_deployment" "project" {
  wait_for_rollout = false # Allows broken deployments

  metadata {
    name = "${var.project_name}-deployment"
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        App = var.project_name
      }
    }
    template {
      metadata {
        labels = {
          App = var.project_name
        }
      }
      spec {
        container {
          image = local.container_image
          name  = "api"
          image_pull_policy = "Always"

          port {
            container_port = 8080
          }

          resources {
            requests = {
              cpu    = var.api_container_request_cpu
              memory = var.api_container_request_mem
            }
          }
        }

        dynamic "container" {
          for_each = var.workers
          iterator = worker

          content {
            image = local.container_image
            name  = "worker-${worker.key}"
            image_pull_policy = "Always"
            command = ["php"]
            args = split(" ", replace(worker.value, "/^php /", ""))

            resources {
              requests = {
                cpu    = var.worker_container_request_cpu
                memory = var.worker_container_request_mem
              }
            }
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      spec.0.template.0.spec.0.container.0.image,
      ## Exclude all worker nodes if present
      spec.0.template.0.spec.0.container.1.image,
      spec.0.template.0.spec.0.container.2.image,
      spec.0.template.0.spec.0.container.3.image,
      spec.0.template.0.spec.0.container.4.image,
      spec.0.template.0.spec.0.container.5.image,
      spec.0.template.0.spec.0.container.6.image,
      spec.0.template.0.spec.0.container.7.image,
      spec.0.template.0.spec.0.container.8.image,
      spec.0.template.0.spec.0.container.9.image
    ]
  }
}
