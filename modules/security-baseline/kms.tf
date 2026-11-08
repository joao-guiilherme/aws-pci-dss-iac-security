###############################################################################
# KMS: uma CMK por finalidade (separação de funções e menor raio de impacto)
#   data    -> RDS, ElastiCache, ECR, EBS
#   secrets -> Secrets Manager
#   logs    -> CloudWatch Logs
#   audit   -> S3 de auditoria (CloudTrail/Config)
#   alerts  -> SNS de alertas de segurança
###############################################################################

locals {
  keys = {
    data    = { description = "Dados em repouso (RDS, ElastiCache, ECR, EBS)", services = [], mode = "none" }
    secrets = { description = "AWS Secrets Manager", services = [], mode = "none" }
    logs    = { description = "CloudWatch Logs", services = ["logs.${var.region}.amazonaws.com"], mode = "enc_context" }
    audit   = { description = "Bucket de auditoria (CloudTrail/Config)", services = ["cloudtrail.amazonaws.com", "config.amazonaws.com"], mode = "source_account" }
    alerts  = { description = "SNS de alertas de seguranca", services = ["events.amazonaws.com", "cloudwatch.amazonaws.com"], mode = "service_only" }
  }
}

data "aws_iam_policy_document" "key" {
  for_each = var.create_cmk ? local.keys : {}

  # Delega a administração às políticas IAM da conta (padrão AWS). O controle fino
  # é feito por IAM (ex.: role de execução do ECS recebe kms:Decrypt só na chave 'secrets').
  statement {
    sid       = "EnableIAMPolicies"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_id}:root"]
    }
  }

  dynamic "statement" {
    for_each = each.value.mode == "enc_context" ? [1] : []

    content {
      sid    = "AllowCloudWatchLogs"
      effect = "Allow"
      actions = [
        "kms:Encrypt*",
        "kms:Decrypt*",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:Describe*",
      ]
      resources = ["*"]

      principals {
        type        = "Service"
        identifiers = each.value.services
      }

      condition {
        test     = "ArnLike"
        variable = "kms:EncryptionContext:aws:logs:arn"
        values   = ["arn:aws:logs:${var.region}:${var.account_id}:*"]
      }
    }
  }

  dynamic "statement" {
    for_each = each.value.mode == "source_account" ? [1] : []

    content {
      sid    = "AllowAuditServices"
      effect = "Allow"
      actions = [
        "kms:Decrypt",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]
      resources = ["*"]

      principals {
        type        = "Service"
        identifiers = each.value.services
      }

      condition {
        test     = "StringEquals"
        variable = "aws:SourceAccount"
        values   = [var.account_id]
      }
    }
  }

  dynamic "statement" {
    for_each = each.value.mode == "service_only" ? [1] : []

    content {
      sid    = "AllowEventsAndAlarmsToPublish"
      effect = "Allow"
      actions = [
        "kms:Decrypt",
        "kms:GenerateDataKey*",
      ]
      resources = ["*"]

      principals {
        type        = "Service"
        identifiers = each.value.services
      }
    }
  }
}

resource "aws_kms_key" "this" {
  for_each = var.create_cmk ? local.keys : {}

  description             = "${var.name} - ${each.value.description}"
  enable_key_rotation     = true
  deletion_window_in_days = var.kms_deletion_window_days
  policy                  = data.aws_iam_policy_document.key[each.key].json

  tags = merge(var.tags, { Name = "${var.name}-${each.key}", Purpose = each.key })
}

resource "aws_kms_alias" "this" {
  for_each = var.create_cmk ? local.keys : {}

  name          = "alias/${var.name}-${each.key}"
  target_key_id = aws_kms_key.this[each.key].key_id
}
