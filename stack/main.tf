data "aws_caller_identity" "current" {}

locals {
  sid        = split("-", var.scenario)[0] # s1 | s2 | s3
  name       = "${var.project}-${local.sid}"
  account_id = data.aws_caller_identity.current.account_id

  tags = {
    Project            = var.project
    Scenario           = var.scenario
    ManagedBy          = "terraform"
    Owner              = var.owner
    DataClassification = "cde"
    PCIScope           = "in-scope"
  }

  # Sub-redes derivadas do CIDR da VPC: /24 por camada e por AZ
  public_subnet_cidrs = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 8, i)]
  app_subnet_cidrs    = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 8, 10 + i)]
  data_subnet_cidrs   = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 8, 20 + i)]

  # CMKs (null quando use_cmk = false => chaves gerenciadas pela AWS)
  kms         = module.security_baseline.kms_key_arns
  kms_data    = lookup(local.kms, "data", null)
  kms_secrets = lookup(local.kms, "secrets", null)
  kms_logs    = lookup(local.kms, "logs", null)

  # Catálogo de serviços (substitui 4 arquivos .tf quase idênticos do repositório original)
  services = {
    checkout-gateway = {
      exposure      = "public"
      subdomain     = "checkout"
      desired_count = var.service_desired_count
      database      = "primary"
      redis         = true
      secrets       = ["DATABASE_USERNAME", "DATABASE_PASSWORD", "REDIS_PASSWORD", "AES_CRYPTO_KEY", "AES_CRYPTO_SALT"]
    }
    payments-api = {
      exposure      = "public"
      subdomain     = "api"
      desired_count = var.service_desired_count
      database      = "primary"
      secrets       = ["DATABASE_USERNAME", "DATABASE_PASSWORD"]
    }
    admin-api = {
      exposure      = "internal"
      subdomain     = "admin"
      desired_count = var.service_desired_count
      database      = "primary"
      secrets       = ["DATABASE_USERNAME", "DATABASE_PASSWORD", "JWT_SIGNING_KEY"]
    }
    query-api = {
      exposure      = "internal"
      subdomain     = "query"
      desired_count = var.service_desired_count
      database      = "replica"
      redis         = true
      secrets       = ["DATABASE_USERNAME", "DATABASE_PASSWORD", "REDIS_PASSWORD"]
    }
  }

  secret_refs = {
    DATABASE_USERNAME = { arn = module.data.secret_arns.db_master, json_key = "username" }
    DATABASE_PASSWORD = { arn = module.data.secret_arns.db_master, json_key = "password" }
    REDIS_PASSWORD    = { arn = module.data.secret_arns.redis_auth }
    JWT_SIGNING_KEY   = { arn = module.data.secret_arns.app["jwt-signing-key"] }
    AES_CRYPTO_KEY    = { arn = module.data.secret_arns.app["aes-crypto-key"] }
    AES_CRYPTO_SALT   = { arn = module.data.secret_arns.app["aes-crypto-salt"] }
  }
}

###############################################################################
# 1) Baseline de segurança (KMS, CloudTrail, Config, GuardDuty, Security Hub...)
###############################################################################
module "security_baseline" {
  source = "../modules/security-baseline"

  name       = local.name
  region     = var.aws_region
  account_id = local.account_id

  create_cmk               = var.use_cmk
  enable_account_hardening = var.enable_account_hardening
  enable_cloudtrail        = var.enable_cloudtrail
  enable_config            = var.enable_config
  enable_guardduty         = var.enable_guardduty
  enable_securityhub       = var.enable_securityhub
  enable_inspector         = var.enable_inspector
  enable_access_analyzer   = var.enable_access_analyzer
  enable_alerting          = var.enable_alerting
  alert_email              = var.alert_email
  log_retention_days       = var.log_retention_days
  audit_bucket_object_lock = var.audit_bucket_object_lock
}

###############################################################################
# 2) Rede segmentada
###############################################################################
module "network" {
  source = "../modules/network"

  name                  = local.name
  region                = var.aws_region
  vpc_cidr              = var.vpc_cidr
  azs                   = var.azs
  public_subnet_cidrs   = local.public_subnet_cidrs
  app_subnet_cidrs      = local.app_subnet_cidrs
  data_subnet_cidrs     = local.data_subnet_cidrs
  nat_per_az            = var.nat_per_az
  enable_flow_logs      = var.enable_flow_logs
  enable_vpc_endpoints  = var.enable_vpc_endpoints
  enable_data_tier_nacl = var.enable_data_tier_nacl
  kms_logs_key_arn      = local.kms_logs
  log_retention_days    = var.log_retention_days
}

###############################################################################
# 3) Dados e segredos
###############################################################################
module "data" {
  source = "../modules/data"

  name            = local.name
  vpc_id          = module.network.vpc_id
  data_subnet_ids = module.network.data_subnet_ids

  kms_data_key_arn    = local.kms_data
  kms_secrets_key_arn = local.kms_secrets
  kms_logs_key_arn    = local.kms_logs
  log_retention_days  = var.log_retention_days

  rds_instance_class         = var.rds_instance_class
  rds_replica_instance_class = var.rds_instance_class
  rds_multi_az               = var.rds_multi_az
  rds_deletion_protection    = var.rds_deletion_protection
  rds_skip_final_snapshot    = var.rds_skip_final_snapshot
  rds_backup_retention_days  = var.rds_backup_retention_days
  rds_create_replica         = var.rds_create_replica
  rds_enforce_tls            = var.rds_enforce_tls
  rds_audit_logging          = var.rds_audit_logging
  rds_iam_auth               = var.rds_iam_auth
  rds_performance_insights   = var.rds_performance_insights
  redis_replicas_per_shard   = var.redis_replicas_per_shard
}

###############################################################################
# 4) Borda: DNS, TLS, ALBs, WAF
###############################################################################
module "edge" {
  source = "../modules/edge"

  name       = local.name
  region     = var.aws_region
  account_id = local.account_id

  domain              = var.domain_name
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  internal_subnet_ids = module.network.app_subnet_ids
  admin_cidrs         = var.admin_cidrs

  ssl_policy                 = var.alb_ssl_policy
  enable_waf                 = var.enable_waf
  enable_access_logs         = var.enable_alb_access_logs
  enable_deletion_protection = var.alb_deletion_protection
  kms_logs_key_arn           = local.kms_logs
  log_retention_days         = var.log_retention_days
  access_logs_retention_days = max(var.log_retention_days, 365)
}

###############################################################################
# 5) Workload: ECS Fargate + ECR + IAM por serviço
###############################################################################
module "workload" {
  source = "../modules/workload"

  name       = local.name
  region     = var.aws_region
  account_id = local.account_id

  vpc_id          = module.network.vpc_id
  vpc_cidr        = module.network.vpc_cidr
  app_subnet_ids  = module.network.app_subnet_ids
  domain          = var.domain_name
  route53_zone_id = module.edge.zone_id
  public_alb      = module.edge.public_alb
  internal_alb    = module.edge.internal_alb

  rds_security_group_id   = module.data.rds_security_group_id
  redis_security_group_id = module.data.redis_security_group_id
  redis_endpoint          = module.data.redis_endpoint
  db_urls = {
    primary = module.data.db_jdbc_url
    replica = coalesce(module.data.db_replica_jdbc_url, module.data.db_jdbc_url)
  }
  secret_refs = local.secret_refs

  kms_logs_key_arn    = local.kms_logs
  kms_data_key_arn    = local.kms_data
  kms_secrets_key_arn = local.kms_secrets

  services                  = local.services
  image_tag                 = var.image_tag
  s3_prefix_list_id         = module.network.s3_prefix_list_id
  enable_s3_endpoint_egress = var.enable_vpc_endpoints
  egress_allowed_cidrs      = var.egress_allowed_cidrs
  log_retention_days        = var.log_retention_days

  enable_container_insights = var.enable_container_insights
  harden_containers         = var.harden_containers
  enable_autoscaling        = var.enable_autoscaling
}
