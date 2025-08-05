resource "kubernetes_namespace_v1" "scheduler" {
  metadata {
    name = "default-scheduler"
  }
}
