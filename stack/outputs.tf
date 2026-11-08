output "scenario" {
  value = var.scenario
}

output "service_urls" {
  value = module.workload.service_urls
}

output "ecr_repositories" {
  value = module.workload.ecr_repositories
}

output "dns_name_servers" {
  description = "Delegue estes NS no registrador do domínio."
  value       = module.edge.name_servers
}

output "nat_public_ips" {
  value = module.network.nat_public_ips
}

output "security_posture" {
  description = "Postura de segurança consolidada do cenário (insumo para testes e evidências do TCC)."
  value = {
    scenario           = var.scenario
    baseline           = module.security_baseline.enabled_controls
    network            = module.network.posture
    data               = module.data.posture
    edge               = module.edge.posture
    workload           = module.workload.posture
    log_retention_days = var.log_retention_days
  }
}

output "audit_bucket_id" {
  description = "ID do bucket de auditoria, ou null quando desabilitado."
  value       = module.security_baseline.audit_bucket
}

output "audit_bucket_count" {
  description = "Quantidade de buckets de auditoria planejados no cenario."
  value       = module.security_baseline.audit_bucket_count
}
