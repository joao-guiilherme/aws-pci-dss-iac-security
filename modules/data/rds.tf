###############################################################################
# RDS PostgreSQL - dados de pagamento (PCI DSS 3.5.1, 4.2.1, 8.3.x, 10.2.1)
###############################################################################

locals {
  db_name = "appdb"

  db_audit_parameters = [
    { name = "log_connections", value = "1", apply_method = "immediate" },
    { name = "log_disconnections", value = "1", apply_method = "immediate" },
    { name = "shared_preload_libraries", value = "pgaudit", apply_method = "pending-reboot" },
    # Nao registrar parametros SQL para evitar exposicao de dados sensiveis em logs.
    { name = "pgaudit.log", value = "ddl,write,role", apply_method = "immediate" },
  ]
}

resource "aws_security_group" "rds" {
  name        = "${var.name}-rds-sg"
  description = "RDS PostgreSQL: acesso somente a partir dos SGs das aplicacoes (regras em workload)"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-rds-sg" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db"
  subnet_ids = var.data_subnet_ids

  tags = merge(var.tags, { Name = "${var.name}-db-subnet-group" })
}

resource "aws_db_parameter_group" "this" {
  name_prefix = "${var.name}-pg16-"
  family      = "postgres16"
  description = "Parametros de seguranca ${var.name}"

  dynamic "parameter" {
    for_each = var.rds_enforce_tls ? [1] : []

    content {
      name         = "rds.force_ssl"
      value        = "1"
      apply_method = "immediate"
    }
  }

  dynamic "parameter" {
    for_each = var.rds_enforce_tls ? [1] : []

    content {
      name         = "password_encryption"
      value        = "scram-sha-256"
      apply_method = "immediate"
    }
  }

  dynamic "parameter" {
    for_each = var.rds_audit_logging ? local.db_audit_parameters : []

    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

data "aws_iam_policy_document" "rds_monitoring_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_monitoring" {
  count = var.rds_audit_logging ? 1 : 0

  name               = "${var.name}-rds-enhanced-monitoring"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  count = var.rds_audit_logging ? 1 : 0

  role       = aws_iam_role.rds_monitoring[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_db_instance" "primary" {
  identifier     = "${var.name}-pg"
  engine         = "postgres"
  engine_version = var.rds_engine_version
  instance_class = var.rds_instance_class

  db_name  = local.db_name
  username = "app_admin"

  # Senha gerada e rotacionável pelo RDS no Secrets Manager: nao passa pelo state do Terraform
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_secrets_key_arn

  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.rds_max_allocated_storage > 0 ? var.rds_max_allocated_storage : null
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = var.kms_data_key_arn

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  parameter_group_name   = aws_db_parameter_group.this.name

  multi_az                            = var.rds_multi_az
  iam_database_authentication_enabled = var.rds_iam_auth
  auto_minor_version_upgrade          = true
  copy_tags_to_snapshot               = true

  backup_retention_period   = var.rds_backup_retention_days
  backup_window             = "05:00-06:00"
  maintenance_window        = "sun:06:30-sun:07:30"
  deletion_protection       = var.rds_deletion_protection
  skip_final_snapshot       = var.rds_skip_final_snapshot
  final_snapshot_identifier = var.rds_skip_final_snapshot ? null : "${var.name}-pg-final"

  enabled_cloudwatch_logs_exports = var.rds_audit_logging ? ["postgresql", "upgrade"] : []
  monitoring_interval             = var.rds_audit_logging ? 60 : 0
  monitoring_role_arn             = var.rds_audit_logging ? aws_iam_role.rds_monitoring[0].arn : null

  performance_insights_enabled    = var.rds_performance_insights
  performance_insights_kms_key_id = var.rds_performance_insights ? var.kms_data_key_arn : null

  tags = merge(var.tags, { Name = "${var.name}-pg", DataClassification = "cde" })

  depends_on = [aws_iam_role_policy_attachment.rds_monitoring]
}

resource "aws_db_instance" "replica" {
  #checkov:skip=CKV_AWS_133:Backups sao realizados a partir da instancia primaria; replica serve apenas leitura (query-api).
  count = var.rds_create_replica ? 1 : 0

  identifier          = "${var.name}-pg-replica"
  replicate_source_db = aws_db_instance.primary.identifier
  instance_class      = var.rds_replica_instance_class
  multi_az            = var.rds_multi_az

  storage_encrypted      = true
  kms_key_id             = var.kms_data_key_arn
  vpc_security_group_ids = [aws_security_group.rds.id]
  parameter_group_name   = aws_db_parameter_group.this.name
  publicly_accessible    = false

  iam_database_authentication_enabled = var.rds_iam_auth
  auto_minor_version_upgrade          = true
  copy_tags_to_snapshot               = true
  deletion_protection                 = var.rds_deletion_protection
  skip_final_snapshot                 = true

  enabled_cloudwatch_logs_exports = var.rds_audit_logging ? ["postgresql", "upgrade"] : []
  monitoring_interval             = var.rds_audit_logging ? 60 : 0
  monitoring_role_arn             = var.rds_audit_logging ? aws_iam_role.rds_monitoring[0].arn : null

  performance_insights_enabled    = var.rds_performance_insights
  performance_insights_kms_key_id = var.rds_performance_insights ? var.kms_data_key_arn : null

  tags = merge(var.tags, { Name = "${var.name}-pg-replica", DataClassification = "cde" })
}
