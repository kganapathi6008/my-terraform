resource "kubernetes_ingress_v1" "project" {
  metadata {
    name        = "${var.project_name}-ingress"
    namespace   = "default"
    annotations = {
      "alb.ingress.kubernetes.io/scheme"              = var.is_private ? "internal" : "internet-facing"
      "alb.ingress.kubernetes.io/target-type"         = "ip"
      "alb.ingress.kubernetes.io/group.name"          = var.is_private ? "ingress-dev-group-internal" : "ingress-dev-group-internet-facing"
      "alb.ingress.kubernetes.io/listen-ports"        = jsonencode([{HTTP = 80},{HTTPS = 443}])
      "alb.ingress.kubernetes.io/ssl-redirect"        = 443
      "alb.ingress.kubernetes.io/certificate-arn"     = var.certificate_arn
      "alb.ingress.kubernetes.io/security-groups"     = var.security_groups
      "alb.ingress.kubernetes.io/manage-backend-security-group-rules" = true
    }
  }
  spec {
    ingress_class_name = "alb"
    rule {
      host = var.domain_name
      http {
        path {
          path = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "${var.project_name}-service"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}
