###############################################################################
# CENÁRIO 3 - HARDENED (todos os controles automatizáveis por IaC habilitados)
###############################################################################
scenario = "s3-hardened"

# Rede
nat_per_az            = true
enable_flow_logs      = true
enable_vpc_endpoints  = true
enable_data_tier_nacl = true

# Criptografia / logs (PCI DSS 10.5.1: 12 meses)
use_cmk            = true
log_retention_days = 400

# Dados
rds_instance_class        = "db.t4g.medium"
rds_multi_az              = true
rds_deletion_protection   = true
rds_skip_final_snapshot   = false
rds_backup_retention_days = 35
rds_create_replica        = true
rds_enforce_tls           = true
rds_audit_logging         = true
rds_iam_auth              = true
rds_performance_insights  = true
redis_replicas_per_shard  = 1

# Borda
enable_waf              = true
enable_alb_access_logs  = true
alb_deletion_protection = true
alb_ssl_policy          = "ELBSecurityPolicy-TLS13-1-2-2021-06"

# Workload
harden_containers         = true
enable_container_insights = true
enable_autoscaling        = true
service_desired_count     = 2

# Baseline de segurança da conta
enable_account_hardening = true
enable_cloudtrail        = true
enable_config            = true
enable_guardduty         = true
enable_securityhub       = true
enable_inspector         = true
enable_access_analyzer   = true
enable_alerting          = true


# S3 Hardened: sem saída HTTPS genérica para a internet.
# Acesso privado a serviços AWS deve ocorrer via VPC Endpoints.
# Destinos externos exigem autorização explícita.
egress_allowed_cidrs = []

# Protecao WORM dos logs de auditoria
audit_bucket_object_lock = true
