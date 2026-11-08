variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "app_subnet_ids" {
  type = list(string)
}

variable "domain" {
  type = string
}

variable "route53_zone_id" {
  type = string
}

# ---- Integração com módulo edge ----
variable "public_alb" {
  description = "Saída public_alb do módulo edge."
  type = object({
    arn          = string
    dns_name     = string
    zone_id      = string
    sg_id        = string
    listener_arn = string
  })
}

variable "internal_alb" {
  description = "Saída internal_alb do módulo edge."
  type = object({
    arn          = string
    dns_name     = string
    zone_id      = string
    sg_id        = string
    listener_arn = string
  })
}

# ---- Integração com módulo data ----
variable "rds_security_group_id" {
  type = string
}

variable "redis_security_group_id" {
  type = string
}

variable "redis_endpoint" {
  type = string
}

variable "db_urls" {
  description = "URLs JDBC: chaves 'primary' e 'replica'."
  type        = map(string)
}

variable "secret_refs" {
  description = "Mapa NOME_DA_VARIAVEL_DE_AMBIENTE -> origem do segredo (ARN + chave JSON opcional)."
  type = map(object({
    arn      = string
    json_key = optional(string)
  }))
}

# ---- Chaves ----
variable "kms_logs_key_arn" {
  type    = string
  default = null
}

variable "kms_data_key_arn" {
  description = "CMK usada no ECR."
  type        = string
  default     = null
}

variable "kms_secrets_key_arn" {
  description = "CMK dos segredos (concede kms:Decrypt às roles de execução)."
  type        = string
  default     = null
}

# ---- Serviços ----
variable "services" {
  description = "Mapa de serviços ECS Fargate."
  type = map(object({
    exposure          = string # public | internal
    subdomain         = string
    port              = optional(number, 8080)
    cpu               = optional(number, 256)
    memory            = optional(number, 1024)
    desired_count     = optional(number, 1)
    health_check_path = optional(string, "/actuator/health")
    database          = optional(string, "none") # primary | replica | none
    redis             = optional(bool, false)
    secrets           = optional(list(string), [])
    environment       = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for s in values(var.services) : contains(["public", "internal"], s.exposure)])
    error_message = "exposure deve ser 'public' ou 'internal'."
  }

  validation {
    condition     = alltrue([for s in values(var.services) : contains(["primary", "replica", "none"], s.database)])
    error_message = "database deve ser 'primary', 'replica' ou 'none'."
  }
}

variable "image_tag" {
  description = "Tag da imagem (ECR é IMMUTABLE: nunca use 'latest' em produção)."
  type        = string
  default     = "0.0.0"
}

variable "app_profile" {
  description = "Valor de SPRING_PROFILES_ACTIVE (ou equivalente)."
  type        = string
  default     = "lab"
}

variable "cpu_architecture" {
  type    = string
  default = "X86_64"
}

variable "egress_allowed_cidrs" {
  description = "Destinos permitidos para HTTPS (443) de saída das tarefas. Restrinja em produção."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "log_retention_days" {
  type    = number
  default = 400
}

variable "enable_container_insights" {
  type    = bool
  default = true
}

variable "harden_containers" {
  description = "readonlyRootFilesystem + drop de todas as capabilities Linux."
  type        = bool
  default     = true
}

variable "enable_autoscaling" {
  type    = bool
  default = true
}

variable "autoscaling_max_multiplier" {
  type    = number
  default = 4
}

variable "tags" {
  type    = map(string)
  default = {}
}

# Prefix list do S3 recebida do modulo de rede
variable "s3_prefix_list_id" {
  description = "Prefix list do S3 para HTTPS sem saida irrestrita."
  type        = string
  default     = null
}


variable "enable_s3_endpoint_egress" {
  description = "Habilita HTTPS para S3 via prefix list gerenciada."
  type        = bool
  default     = false
}
