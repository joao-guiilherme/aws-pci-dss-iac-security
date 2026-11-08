###############################################################################
# Identificação
###############################################################################
variable "project" {
  description = "Nome curto do projeto (prefixo de recursos)."
  type        = string
  default     = "tcc-pci"
}

variable "scenario" {
  description = "Cenário experimental (nível de aplicação de controles)."
  type        = string

  validation {
    condition     = contains(["s1-baseline", "s2-intermediate", "s3-hardened"], var.scenario)
    error_message = "scenario deve ser s1-baseline, s2-intermediate ou s3-hardened."
  }
}

variable "aws_region" {
  type    = string
  default = "sa-east-1"
}

variable "azs" {
  description = "AZs usadas (mínimo 2)."
  type        = list(string)
  default     = ["sa-east-1a", "sa-east-1b"]
}

variable "allowed_account_ids" {
  description = "IDs de conta autorizados (guardrail). Vazio = sem restrição."
  type        = list(string)
  default     = []
}

variable "owner" {
  type    = string
  default = "tcc-computer-engineering"
}

variable "vpc_cidr" {
  type    = string
  default = "10.30.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr inválido."
  }
}

variable "domain_name" {
  description = "Domínio que você controla (a zona Route 53 será criada e precisa ser delegada)."
  type        = string
  default     = "pci-lab.example.com"
}

variable "admin_cidrs" {
  description = "CIDRs com acesso ao ALB interno (VPN/Direct Connect). Vazio = ninguém."
  type        = list(string)
  default     = []
}

variable "egress_allowed_cidrs" {
  description = "Destinos HTTPS (443) de saída das tarefas."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "alert_email" {
  type    = string
  default = ""
}

###############################################################################
# Controles de REDE
###############################################################################
variable "nat_per_az" {
  type = bool
}

variable "enable_flow_logs" {
  type = bool
}

variable "enable_vpc_endpoints" {
  type = bool
}

variable "enable_data_tier_nacl" {
  type = bool
}

###############################################################################
# Controles de CRIPTOGRAFIA / LOGS
###############################################################################
variable "use_cmk" {
  description = "true = CMKs dedicadas; false = chaves gerenciadas pela AWS."
  type        = bool
}

variable "log_retention_days" {
  description = "Retenção de logs (valores válidos do CloudWatch). PCI DSS 10.5.1 => >= 365."
  type        = number

  validation {
    condition     = contains([30, 60, 90, 120, 150, 180, 365, 400, 545, 731], var.log_retention_days)
    error_message = "Use um valor de retenção válido do CloudWatch Logs."
  }
}

###############################################################################
# Controles de DADOS
###############################################################################
variable "rds_instance_class" {
  type = string
}

variable "rds_multi_az" {
  type = bool
}

variable "rds_deletion_protection" {
  type = bool
}

variable "rds_skip_final_snapshot" {
  type = bool
}

variable "rds_backup_retention_days" {
  type = number
}

variable "rds_create_replica" {
  type = bool
}

variable "rds_enforce_tls" {
  type = bool
}

variable "rds_audit_logging" {
  type = bool
}

variable "rds_iam_auth" {
  type = bool
}

variable "rds_performance_insights" {
  type = bool
}

variable "redis_replicas_per_shard" {
  type = number
}

###############################################################################
# Controles de BORDA
###############################################################################
variable "enable_waf" {
  type = bool
}

variable "enable_alb_access_logs" {
  type = bool
}

variable "alb_deletion_protection" {
  type = bool
}

variable "alb_ssl_policy" {
  description = "Política TLS dos listeners HTTPS."
  type        = string
}

###############################################################################
# Controles de WORKLOAD
###############################################################################
variable "harden_containers" {
  type = bool
}

variable "enable_container_insights" {
  type = bool
}

variable "enable_autoscaling" {
  type = bool
}

variable "service_desired_count" {
  type = number
}

variable "image_tag" {
  type    = string
  default = "0.0.0"
}

###############################################################################
# Baseline de SEGURANÇA da conta
###############################################################################
variable "enable_account_hardening" {
  type = bool
}

variable "enable_cloudtrail" {
  type = bool
}

variable "enable_config" {
  type = bool
}

variable "enable_guardduty" {
  type = bool
}

variable "enable_securityhub" {
  type = bool
}

variable "enable_inspector" {
  type = bool
}

variable "enable_access_analyzer" {
  type = bool
}

variable "enable_alerting" {
  type = bool
}

variable "audit_bucket_object_lock" {
  type    = bool
  default = false
}
