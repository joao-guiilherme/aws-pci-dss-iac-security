variable "name" {
  description = "Prefixo de nomes dos recursos (ex.: tcc-pci-s3)."
  type        = string
}

variable "region" {
  description = "Região AWS (usada nos service names dos VPC endpoints)."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR da VPC."
  type        = string
}

variable "azs" {
  description = "Zonas de disponibilidade (mínimo 2 para alta disponibilidade)."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2
    error_message = "Use pelo menos 2 AZs (Well-Architected: Reliability)."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDRs das subnets públicas (ALB público e NAT). Um por AZ."
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "CIDRs das subnets privadas de aplicação (ECS, ALB interno). Um por AZ."
  type        = list(string)
}

variable "data_subnet_cidrs" {
  description = "CIDRs das subnets isoladas de dados (RDS/Redis). Sem rota para a internet. Um por AZ."
  type        = list(string)
}

variable "nat_per_az" {
  description = "true = um NAT Gateway por AZ (resiliente); false = um único NAT (menor custo)."
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Habilita VPC Flow Logs (PCI DSS 10.2.1)."
  type        = bool
  default     = true
}

variable "enable_vpc_endpoints" {
  description = "Cria VPC endpoints (S3, ECR, Logs, Secrets Manager) para tráfego privado até serviços AWS."
  type        = bool
  default     = true
}

variable "enable_data_tier_nacl" {
  description = "Aplica NACL restritiva nas subnets de dados (defesa em profundidade, PCI DSS 1.4.x)."
  type        = bool
  default     = true
}

variable "kms_logs_key_arn" {
  description = "ARN da CMK usada para criptografar log groups. null = sem CMK."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Retenção dos Flow Logs em dias (PCI DSS 10.5.1 exige 12 meses)."
  type        = number
  default     = 400
}

variable "tags" {
  description = "Tags adicionais."
  type        = map(string)
  default     = {}
}
