variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "data_subnet_ids" {
  type = list(string)
}

# ---- Chaves KMS (null = chave gerenciada pela AWS) ----
variable "kms_data_key_arn" {
  type    = string
  default = null
}

variable "kms_secrets_key_arn" {
  type    = string
  default = null
}

variable "kms_logs_key_arn" {
  type    = string
  default = null
}

variable "log_retention_days" {
  type    = number
  default = 400
}

# ---- RDS PostgreSQL ----
variable "rds_engine_version" {
  description = "Versão major do PostgreSQL (minor atualizada automaticamente)."
  type        = string
  default     = "16"
}

variable "rds_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "rds_replica_instance_class" {
  type    = string
  default = "db.t4g.medium"
}

variable "rds_allocated_storage" {
  type    = number
  default = 20
}

variable "rds_max_allocated_storage" {
  description = "Limite de autoscaling de armazenamento (0 desabilita)."
  type        = number
  default     = 100
}

variable "rds_multi_az" {
  type    = bool
  default = true
}

variable "rds_deletion_protection" {
  type    = bool
  default = true
}

variable "rds_skip_final_snapshot" {
  type    = bool
  default = false
}

variable "rds_backup_retention_days" {
  type    = number
  default = 35
}

variable "rds_create_replica" {
  type    = bool
  default = true
}

variable "rds_enforce_tls" {
  description = "Força TLS (rds.force_ssl) e SCRAM-SHA-256 (PCI DSS 4.2.1 / 8.3.2)."
  type        = bool
  default     = true
}

variable "rds_audit_logging" {
  description = "pgaudit, logs no CloudWatch, Enhanced Monitoring (PCI DSS 10.2.1)."
  type        = bool
  default     = true
}

variable "rds_iam_auth" {
  type    = bool
  default = true
}

variable "rds_performance_insights" {
  description = "Requer classe >= db.t4g.medium."
  type        = bool
  default     = false
}

# ---- ElastiCache Redis ----
variable "redis_node_type" {
  type    = string
  default = "cache.t4g.small"
}

variable "redis_replicas_per_shard" {
  description = "0 = sem réplica/failover (baseline); 1+ = alta disponibilidade."
  type        = number
  default     = 1
}

variable "redis_snapshot_retention_days" {
  type    = number
  default = 7
}

# ---- Secrets ----
variable "secret_recovery_days" {
  type    = number
  default = 7
}

variable "app_secret_names" {
  description = "Nomes dos 'containers' de segredo de aplicação (valores definidos fora do Terraform)."
  type        = list(string)
  default     = ["jwt-signing-key", "aes-crypto-key", "aes-crypto-salt"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
