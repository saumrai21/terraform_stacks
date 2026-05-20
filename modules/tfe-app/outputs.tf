output "namespace" { value = kubernetes_namespace.tfe.metadata[0].name }
output "helm_release_name" { value = helm_release.tfe.name }
