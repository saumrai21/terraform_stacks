locals {
  docker_config_json = jsonencode({
    auths = {
      "images.releases.hashicorp.com" = {
        username = var.registry_username
        password = var.registry_password
        auth     = base64encode("${var.registry_username}:${var.registry_password}")
      }
    }
  })

  tfe_env = {
    TFE_HOSTNAME                         = var.tfe_hostname
    TFE_ENCRYPTION_PASSWORD              = var.tfe_encryption_password
    TFE_DATABASE_HOST                    = "${var.database_host}:${var.database_port}"
    TFE_DATABASE_NAME                    = var.database_name
    TFE_DATABASE_USER                    = var.database_user
    TFE_DATABASE_PASSWORD                = var.database_password
    TFE_DATABASE_PARAMETERS              = "sslmode=require"
    TFE_REDIS_HOST                       = var.redis_host
    TFE_REDIS_PORT                       = tostring(var.redis_port)
    TFE_REDIS_PASSWORD                   = var.redis_password
    TFE_REDIS_USE_TLS                    = "true"
    TFE_OBJECT_STORAGE_TYPE              = "s3"
    TFE_OBJECT_STORAGE_S3_BUCKET         = var.object_storage_bucket
    TFE_OBJECT_STORAGE_S3_REGION         = var.object_storage_region
    TFE_LICENSE                          = var.tfe_license
  }
}

resource "kubernetes_namespace" "tfe" {
  metadata {
    name = var.namespace
  }
}

resource "kubernetes_secret" "registry" {
  metadata {
    name      = "terraform-enterprise"
    namespace = kubernetes_namespace.tfe.metadata[0].name
  }

  type = "kubernetes.io/dockerconfigjson"

  data = {
    ".dockerconfigjson" = local.docker_config_json
  }
}

resource "kubernetes_secret" "managed" {
  metadata {
    name      = "terraform-enterprise-managed-secrets"
    namespace = kubernetes_namespace.tfe.metadata[0].name
  }

  data = local.tfe_env
}

resource "helm_release" "tfe" {
  name       = "terraform-enterprise"
  namespace  = kubernetes_namespace.tfe.metadata[0].name
  repository = "https://helm.releases.hashicorp.com"
  chart      = "terraform-enterprise"

  version = var.tfe_chart_version != "" ? var.tfe_chart_version : null

  wait    = true
  timeout = 1800

  values = [yamlencode({
    image = {
      repository = "images.releases.hashicorp.com/hashicorp/terraform-enterprise"
      tag        = var.tfe_version
    }

    imagePullSecrets = [
      { name = kubernetes_secret.registry.metadata[0].name }
    ]

    env = {
      secretRefs = [
        { name = kubernetes_secret.managed.metadata[0].name }
      ]
    }

    service = {
      type = "LoadBalancer"
    }

    securityContext = {
      runAsNonRoot = true
      runAsUser    = 1000
      fsGroup      = 1012
    }
  })]

  depends_on = [
    kubernetes_secret.registry,
    kubernetes_secret.managed
  ]
}
