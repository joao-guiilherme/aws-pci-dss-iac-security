variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "domain" {
  description = "Domínio base (ex.: pci-lab.example.com). A zona Route 53 é criada aqui e precisa ser delegada."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "internal_subnet_ids" {
  description = "Subnets privadas (app) onde o ALB interno é criado."
  type        = list(string)
}

variable "admin_cidrs" {
  description = "CIDRs autorizados a acessar o ALB interno (VPN/Direct Connect/TGW). Vazio = ninguém."
  type        = list(string)
  default     = []
}

variable "ssl_policy" {
  description = "Política TLS dos listeners HTTPS (PCI DSS 4.2.1: TLS 1.2+)."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "enable_waf" {
  description = "WAFv2 com regras gerenciadas no ALB público (PCI DSS 6.4.2)."
  type        = bool
  default     = true
}

variable "waf_rate_limit" {
  description = "Requisições por 5 min por IP antes de bloquear."
  type        = number
  default     = 2000
}

variable "enable_access_logs" {
  description = "Access logs dos ALBs em S3 (PCI DSS 10.2.1)."
  type        = bool
  default     = true
}

variable "enable_deletion_protection" {
  type    = bool
  default = true
}

variable "kms_logs_key_arn" {
  type    = string
  default = null
}

variable "log_retention_days" {
  type    = number
  default = 400
}

variable "access_logs_retention_days" {
  type    = number
  default = 400
}

variable "tags" {
  type    = map(string)
  default = {}
}
