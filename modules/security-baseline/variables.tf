variable "name" {
  description = "Prefixo de nomes (ex.: tcc-pci-s3)."
  type        = string
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "create_cmk" {
  description = "Cria CMKs dedicadas por finalidade (PCI DSS 3.6/3.7). false = chaves gerenciadas pela AWS."
  type        = bool
  default     = true
}

variable "kms_deletion_window_days" {
  type    = number
  default = 30
}

variable "enable_account_hardening" {
  description = "Política de senhas IAM, S3 Block Public Access de conta, EBS encryption by default."
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Trilha multi-região com validação de integridade (PCI DSS 10.2 / 10.3)."
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "AWS Config + regras gerenciadas mapeadas ao PCI DSS (PCI DSS 1.2.7, 2.2, 11.5.2)."
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "GuardDuty com S3, EBS malware, RDS login e Runtime Monitoring ECS (PCI DSS 5.x / 11.5.1)."
  type        = bool
  default     = true
}

variable "enable_securityhub" {
  description = "Security Hub com padrões PCI DSS v4.0.1 e AWS Foundational Security Best Practices."
  type        = bool
  default     = true
}

variable "enable_inspector" {
  description = "Amazon Inspector (scan contínuo de imagens ECR) (PCI DSS 6.3.1 / 11.3.1)."
  type        = bool
  default     = true
}

variable "enable_access_analyzer" {
  description = "IAM Access Analyzer (PCI DSS 7.2.x)."
  type        = bool
  default     = true
}

variable "enable_alerting" {
  description = "SNS + EventBridge + alarmes de métricas do CloudTrail (PCI DSS 10.4.1.1 / 10.7)."
  type        = bool
  default     = true
}

variable "alert_email" {
  description = "E-mail para assinatura do tópico de alertas. Vazio = sem assinatura."
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Retenção dos log groups em dias (PCI DSS 10.5.1: 12 meses)."
  type        = number
  default     = 400
}

variable "audit_log_retention_days" {
  description = "Expiração dos objetos no bucket de auditoria (>= 365)."
  type        = number
  default     = 400
}

variable "audit_bucket_object_lock" {
  description = "Habilita S3 Object Lock (WORM, modo GOVERNANCE) no bucket de auditoria. Dificulta destroy do laboratório."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
