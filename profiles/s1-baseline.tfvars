###############################################################################
# CENÁRIO 1 - BASELINE (controles mínimos / "funciona, mas sem hardening")
# Representa um ambiente provisionado sem práticas de segurança além do básico.
# NÃO USE EM PRODUÇÃO. Objetivo: servir de linha de base para comparação.
###############################################################################
scenario = "s1-baseline"

# Rede
nat_per_az            = false
enable_flow_logs      = false
enable_vpc_endpoints  = false
enable_data_tier_nacl = false

# Criptografia / logs
use_cmk            = false
log_retention_days = 30

# Dados
rds_instance_class        = "db.t4g.small"
rds_multi_az              = false
rds_deletion_protection   = false
rds_skip_final_snapshot   = true
rds_backup_retention_days = 7
rds_create_replica        = false
rds_enforce_tls           = false
rds_audit_logging         = false
rds_iam_auth              = false
rds_performance_insights  = false
redis_replicas_per_shard  = 0

# Borda (política TLS legada que ainda aceita TLS 1.0/1.1)
enable_waf              = false
enable_alb_access_logs  = false
alb_deletion_protection = false
alb_ssl_policy          = "ELBSecurityPolicy-2016-08"

# Workload
harden_containers         = false
enable_container_insights = false
enable_autoscaling        = false
service_desired_count     = 1

# Baseline de segurança da conta
enable_account_hardening = false
enable_cloudtrail        = false
enable_config            = false
enable_guardduty         = false
enable_securityhub       = false
enable_inspector         = false
enable_access_analyzer   = false
enable_alerting          = false
