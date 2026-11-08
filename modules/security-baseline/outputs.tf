output "kms_key_arns" {
  description = "Mapa finalidade -> ARN da CMK (vazio quando create_cmk = false)."
  value       = { for k, v in aws_kms_key.this : k => v.arn }
}

output "alerts_topic_arn" {
  value = try(aws_sns_topic.alerts[0].arn, null)
}

output "audit_bucket" {
  value = try(aws_s3_bucket.audit[0].id, null)
}

output "enabled_controls" {
  description = "Resumo dos controles habilitados (útil como evidência)."
  value = {
    cmk             = var.create_cmk
    account         = var.enable_account_hardening
    cloudtrail      = var.enable_cloudtrail
    config          = var.enable_config
    guardduty       = var.enable_guardduty
    securityhub     = var.enable_securityhub
    inspector       = var.enable_inspector
    access_analyzer = var.enable_access_analyzer
    alerting        = var.enable_alerting
  }
}

output "audit_bucket_count" {
  description = "Quantidade de instancias planejadas do bucket de auditoria."
  value       = length(aws_s3_bucket.audit)
}

# Evidencias declarativas do Object Lock
output "audit_object_lock" {
  description = "Configuracao declarada do Object Lock do bucket de auditoria."
  value = {
    enabled = length(aws_s3_bucket_object_lock_configuration.audit) > 0
    mode = length(aws_s3_bucket_object_lock_configuration.audit) > 0 ? (
      aws_s3_bucket_object_lock_configuration.audit[0].rule[0].default_retention[0].mode
    ) : null
    retention_days = length(aws_s3_bucket_object_lock_configuration.audit) > 0 ? (
      aws_s3_bucket_object_lock_configuration.audit[0].rule[0].default_retention[0].days
    ) : null
  }
}
