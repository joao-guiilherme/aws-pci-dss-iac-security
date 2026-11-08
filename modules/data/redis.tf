###############################################################################
# ElastiCache Redis - fila/cache (PCI DSS 3.5.1, 4.2.1, 8.3.x)
###############################################################################

resource "aws_security_group" "redis" {
  name        = "${var.name}-redis-sg"
  description = "Redis: acesso somente a partir dos SGs das aplicacoes (regras em workload)"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-redis-sg" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_elasticache_subnet_group" "this" {
  name       = "${var.name}-redis"
  subnet_ids = var.data_subnet_ids

  tags = var.tags
}

resource "random_password" "redis" {
  length  = 32
  special = false
}

resource "aws_cloudwatch_log_group" "redis" {
  for_each = var.rds_audit_logging ? toset(["slow-log", "engine-log"]) : toset([])

  name              = "/elasticache/${var.name}/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_logs_key_arn

  tags = var.tags
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = "${var.name}-redis"
  description          = "Fila/cache ${var.name}"
  engine               = "redis"
  engine_version       = "7.1"
  node_type            = var.redis_node_type
  port                 = 6379

  parameter_group_name    = "default.redis7.cluster.on"
  num_node_groups         = 1
  replicas_per_node_group = var.redis_replicas_per_shard

  automatic_failover_enabled = var.redis_replicas_per_shard > 0 ? true : false
  multi_az_enabled           = var.redis_replicas_per_shard > 0 ? true : false

  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = [aws_security_group.redis.id]

  at_rest_encryption_enabled = true
  kms_key_id                 = var.kms_data_key_arn
  transit_encryption_enabled = true
  auth_token                 = random_password.redis.result

  auto_minor_version_upgrade = true
  maintenance_window         = "sun:07:30-sun:08:30"
  snapshot_window            = "05:00-06:00"
  snapshot_retention_limit   = var.redis_snapshot_retention_days

  dynamic "log_delivery_configuration" {
    for_each = var.rds_audit_logging ? { "slow-log" = "slow-log", "engine-log" = "engine-log" } : {}

    content {
      destination      = aws_cloudwatch_log_group.redis[log_delivery_configuration.key].name
      destination_type = "cloudwatch-logs"
      log_format       = "json"
      log_type         = log_delivery_configuration.value
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-redis" })

  lifecycle {
    ignore_changes = [num_cache_clusters]
  }
}
