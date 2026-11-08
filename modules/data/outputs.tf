output "rds_security_group_id" {
  value = aws_security_group.rds.id
}

output "redis_security_group_id" {
  value = aws_security_group.redis.id
}

output "db_jdbc_url" {
  description = "URL JDBC do primário (TLS obrigatório)."
  value       = "jdbc:postgresql://${aws_db_instance.primary.endpoint}/${local.db_name}?sslmode=require"
}

output "db_replica_jdbc_url" {
  description = "URL JDBC da réplica de leitura (null se não criada)."
  value       = try("jdbc:postgresql://${aws_db_instance.replica[0].endpoint}/${local.db_name}?sslmode=require", null)
}

output "redis_endpoint" {
  value = "${aws_elasticache_replication_group.this.configuration_endpoint_address}:6379"
}

output "secret_arns" {
  description = "ARNs dos segredos consumidos pelas aplicações."
  value = {
    db_master  = aws_db_instance.primary.master_user_secret[0].secret_arn
    redis_auth = aws_secretsmanager_secret.redis_auth.arn
    app        = { for k, v in aws_secretsmanager_secret.app : k => v.arn }
  }
}

output "posture" {
  description = "Resumo de postura de segurança dos dados (usado em testes e evidências)."
  value = {
    rds_storage_encrypted     = aws_db_instance.primary.storage_encrypted
    rds_publicly_accessible   = aws_db_instance.primary.publicly_accessible
    rds_multi_az              = aws_db_instance.primary.multi_az
    rds_deletion_protection   = aws_db_instance.primary.deletion_protection
    rds_backup_retention_days = aws_db_instance.primary.backup_retention_period
    rds_iam_auth              = aws_db_instance.primary.iam_database_authentication_enabled
    rds_managed_secret        = aws_db_instance.primary.manage_master_user_password
    rds_force_tls = anytrue([
      for parameter in aws_db_parameter_group.this.parameter :
      parameter.name == "rds.force_ssl" && parameter.value == "1"
    ])
    rds_primary_parameter_group = aws_db_instance.primary.parameter_group_name
    rds_replica_parameter_group = try(aws_db_instance.replica[0].parameter_group_name, null)
    rds_replica_multi_az        = try(aws_db_instance.replica[0].multi_az, null)
    rds_replica_public          = try(aws_db_instance.replica[0].publicly_accessible, null)
    rds_audit_logging           = var.rds_audit_logging
    rds_replica                 = length(aws_db_instance.replica) > 0
    rds_cmk                     = var.kms_data_key_arn != null
    redis_auth_enabled          = true
    redis_failover              = var.redis_replicas_per_shard > 0
  }
}
