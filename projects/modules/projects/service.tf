resource "kubernetes_service" "project" {
  metadata {
    name = "${var.project_name}-service"
  }
  spec {
    selector = {
      App = var.project_name
    }
    port {
      port        = 80
      target_port = 8080
      protocol    = "TCP"
    }

    type = "NodePort"
  }
}
