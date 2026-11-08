###############################################################################
# CENÁRIO 2 - INTERMEDIÁRIO (controles preventivos principais, sem detecção avançada)
###############################################################################
scenario = "s2-intermediate"

# Rede
nat_per_az            = false
enable_flow_logs      = true
enable_vpc_endpoints  = true
enable_data_tier_nacl = false

# Criptografia / logs
use_cmk            = true
log_retention_days = 90

# Dados
rds_instance_class        = "db.t4g.medium"
rds_multi_az              = false
rds_deletion_protection   = true
rds_skip_final_snapshot   = false
rds_backup_retention_days = 14
rds_create_replica        = false
rds_enforce_tls           = true
rds_audit_logging         = false
rds_iam_auth              = false
rds_performance_insights  = false
redis_replicas_per_shard  = 0

# Borda
enable_waf              = true
enable_alb_access_logs  = true
alb_deletion_protection = true
alb_ssl_policy          = "ELBSecurityPolicy-TLS13-1-2-2021-06"

# Workload
harden_containers         = true
enable_container_insights = true
enable_autoscaling        = false
service_desired_count     = 1

# Baseline de segurança da conta
enable_account_hardening = true
enable_cloudtrail        = true
enable_config            = false
enable_guardduty         = true
enable_securityhub       = false
enable_inspector         = false
enable_access_analyzer   = false
enable_alerting          = false
