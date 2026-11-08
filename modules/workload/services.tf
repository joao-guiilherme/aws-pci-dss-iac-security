###############################################################################
# Serviços ECS Fargate (um conjunto de recursos por item de var.services)
###############################################################################

resource "aws_cloudwatch_log_group" "svc" {
  for_each = var.services

  name              = "/ecs/${var.name}/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_logs_key_arn

  tags = var.tags
}

# ----------------------------- Security groups -------------------------------
resource "aws_security_group" "svc" {
  for_each = var.services

  name        = "${var.name}-${each.key}-sg"
  description = "Tarefas ECS ${each.key}: entrada somente do ALB; saida minima"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-${each.key}-sg" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "svc_from_alb" {
  for_each = var.services

  security_group_id            = aws_security_group.svc[each.key].id
  description                  = "Trafego do ALB (${each.value.exposure})"
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  referenced_security_group_id = local.service_alb[each.key].sg_id
}

# ALB -> tarefa (egress do SG do ALB restrito ao SG do serviço)
resource "aws_vpc_security_group_egress_rule" "alb_to_svc" {
  for_each = var.services

  security_group_id            = local.service_alb[each.key].sg_id
  description                  = "ALB para ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  referenced_security_group_id = aws_security_group.svc[each.key].id
}

# Tarefa -> RDS / Redis (e as regras de entrada correspondentes nos SGs de dados)
resource "aws_vpc_security_group_egress_rule" "svc_to_rds" {
  for_each = local.services_with_db

  security_group_id            = aws_security_group.svc[each.key].id
  description                  = "PostgreSQL"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = var.rds_security_group_id
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_svc" {
  for_each = local.services_with_db

  security_group_id            = var.rds_security_group_id
  description                  = "PostgreSQL de ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.svc[each.key].id
}

resource "aws_vpc_security_group_egress_rule" "svc_to_redis" {
  for_each = local.services_with_redis

  security_group_id            = aws_security_group.svc[each.key].id
  description                  = "Redis"
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6379
  referenced_security_group_id = var.redis_security_group_id
}

resource "aws_vpc_security_group_ingress_rule" "redis_from_svc" {
  for_each = local.services_with_redis

  security_group_id            = var.redis_security_group_id
  description                  = "Redis de ${each.key}"
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6379
  referenced_security_group_id = aws_security_group.svc[each.key].id
}

# HTTPS de saída: VPC (endpoints) + destinos permitidos (NAT). Em CDE real, restrinja
# egress_allowed_cidrs aos adquirentes/APIs necessários (PCI DSS 1.3.2).
resource "aws_vpc_security_group_egress_rule" "svc_https_vpc" {
  for_each = var.services

  security_group_id = aws_security_group.svc[each.key].id
  description       = "HTTPS para VPC endpoints"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = var.vpc_cidr
}

# HTTPS para S3 usando prefix list gerenciada pela AWS
resource "aws_vpc_security_group_egress_rule" "svc_https_s3" {
  for_each = var.enable_s3_endpoint_egress ? var.services : {}

  security_group_id = aws_security_group.svc[each.key].id
  description       = "HTTPS para S3 via Gateway Endpoint"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = var.s3_prefix_list_id
}

resource "aws_vpc_security_group_egress_rule" "svc_https_allowed" {
  for_each = {
    for pair in setproduct(keys(var.services), var.egress_allowed_cidrs) :
    "${pair[0]}|${pair[1]}" => { svc = pair[0], cidr = pair[1] }
  }

  security_group_id = aws_security_group.svc[each.value.svc].id
  description       = "HTTPS de saida permitido"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = each.value.cidr
}

# ----------------------------- Task definition -------------------------------
resource "aws_ecs_task_definition" "svc" {
  for_each = var.services

  family                   = "${var.name}-${each.key}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  execution_role_arn       = aws_iam_role.execution[each.key].arn
  task_role_arn            = aws_iam_role.task[each.key].arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = var.cpu_architecture
  }

  # /tmp gravável mesmo com root filesystem somente leitura
  volume {
    name = "tmp"
  }

  container_definitions = jsonencode([
    {
      name      = "app"
      image     = "${aws_ecr_repository.svc[each.key].repository_url}:${var.image_tag}"
      essential = true

      portMappings = [{ containerPort = each.value.port, protocol = "tcp" }]

      readonlyRootFilesystem = var.harden_containers
      privileged             = false

      linuxParameters = {
        initProcessEnabled = true
        capabilities       = { drop = var.harden_containers ? ["ALL"] : [] }
      }

      mountPoints = [{ sourceVolume = "tmp", containerPath = "/tmp", readOnly = false }]

      environment = [for k, v in local.service_env[each.key] : { name = k, value = v }]

      secrets = [
        for env_name, ref in local.service_secrets[each.key] : {
          name      = env_name
          valueFrom = ref.json_key == null ? ref.arn : "${ref.arn}:${ref.json_key}::"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.svc[each.key].name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

# ----------------------------- Target group + roteamento ---------------------
resource "aws_lb_target_group" "svc" {
  #checkov:skip=CKV_AWS_378:ALB->tarefa em HTTP dentro da VPC (subnets privadas). TLS fim-a-fim exige certificado na aplicacao; residual documentado em docs/LIMITATIONS.md.
  for_each = var.services

  name                 = substr("${var.name}-${each.key}", 0, 32)
  port                 = each.value.port
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    path                = each.value.health_check_path
    matcher             = "200-399"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lb_listener_rule" "svc" {
  for_each = var.services

  listener_arn = local.service_alb[each.key].listener_arn
  priority     = local.rule_priority[each.key]

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.svc[each.key].arn
  }

  condition {
    host_header {
      values = ["${each.value.subdomain}.${var.domain}"]
    }
  }
}

resource "aws_route53_record" "svc" {
  for_each = var.services

  zone_id = var.route53_zone_id
  name    = "${each.value.subdomain}.${var.domain}"
  type    = "A"

  alias {
    name                   = local.service_alb[each.key].dns_name
    zone_id                = local.service_alb[each.key].zone_id
    evaluate_target_health = true
  }
}

# ----------------------------- Service ---------------------------------------
resource "aws_ecs_service" "svc" {
  for_each = var.services

  name                               = "${var.name}-${each.key}"
  cluster                            = aws_ecs_cluster.this.id
  task_definition                    = aws_ecs_task_definition.svc[each.key].arn
  desired_count                      = each.value.desired_count
  launch_type                        = "FARGATE"
  platform_version                   = "LATEST"
  enable_execute_command             = false
  health_check_grace_period_seconds  = 60
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  propagate_tags                     = "SERVICE"

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.svc[each.key].arn
    container_name   = "app"
    container_port   = each.value.port
  }

  network_configuration {
    subnets          = var.app_subnet_ids
    security_groups  = [aws_security_group.svc[each.key].id]
    assign_public_ip = false
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })

  # O CD da aplicação registra novas revisões da task definition; o Terraform
  # governa a infraestrutura, não o release (separação IaC x CD).
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  depends_on = [aws_lb_listener_rule.svc, aws_ecs_cluster_capacity_providers.this]
}

# ----------------------------- Autoscaling (Reliability) ---------------------
resource "aws_appautoscaling_target" "svc" {
  for_each = local.autoscaled

  service_namespace  = "ecs"
  scalable_dimension = "ecs:service:DesiredCount"
  resource_id        = "service/${aws_ecs_cluster.this.name}/${aws_ecs_service.svc[each.key].name}"
  min_capacity       = each.value.desired_count
  max_capacity       = each.value.desired_count * var.autoscaling_max_multiplier
}

resource "aws_appautoscaling_policy" "cpu" {
  for_each = local.autoscaled

  name               = "${var.name}-${each.key}-cpu"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.svc[each.key].service_namespace
  scalable_dimension = aws_appautoscaling_target.svc[each.key].scalable_dimension
  resource_id        = aws_appautoscaling_target.svc[each.key].resource_id

  target_tracking_scaling_policy_configuration {
    target_value       = 60
    scale_in_cooldown  = 300
    scale_out_cooldown = 60

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}
