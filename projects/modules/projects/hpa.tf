resource "kubernetes_horizontal_pod_autoscaler" "project" {
  metadata {
    name = "${var.project_name}-hpa"
  }

  spec {
    min_replicas                      = var.hpa_min
    max_replicas                      = var.hpa_max
    target_cpu_utilization_percentage = 80

    scale_target_ref {
      api_version   = "apps/v1"
      kind          = "Deployment"
      name          = "${var.project_name}-deployment"
    }
  }
}
