resource "helm_release" "kubecost" {
  depends_on        = [ module.ebs_csi_irsa_role, module.eks, helm_release.lb, aws_acm_certificate.acm_cert ]

  name              = "kubecost"
  namespace         = "kubecost"
  chart             = "oci://public.ecr.aws/kubecost/cost-analyzer"
  version           = "2.3.5"
  create_namespace  = true
}
