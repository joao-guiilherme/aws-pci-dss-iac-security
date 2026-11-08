locals {
  # Prioridade estável das regras de listener (única por listener)
  service_names = sort(keys(var.services))
  rule_priority = { for i, k in local.service_names : k => (i + 1) * 10 }

  # Resolve segredos e variáveis de ambiente de cada serviço
  service_secrets = {
    for k, s in var.services : k => {
      for env_name in s.secrets : env_name => var.secret_refs[env_name]
    }
  }

  service_env = {
    for k, s in var.services : k => merge(
      { APP_PROFILE = var.app_profile, SPRING_PROFILES_ACTIVE = var.app_profile },
      s.database != "none" ? { DATABASE_URL = var.db_urls[s.database] } : {},
      s.redis ? { REDIS_ENDPOINT = var.redis_endpoint, REDIS_TLS = "true" } : {},
      s.environment,
    )
  }

  # ALB e SG de entrada de cada serviço
  service_alb = {
    for k, s in var.services : k => s.exposure == "public" ? var.public_alb : var.internal_alb
  }

  services_with_db    = { for k, s in var.services : k => s if s.database != "none" }
  services_with_redis = { for k, s in var.services : k => s if s.redis }

  autoscaled = var.enable_autoscaling ? var.services : {}
}
