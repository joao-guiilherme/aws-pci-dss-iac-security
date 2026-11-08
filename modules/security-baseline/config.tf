###############################################################################
# AWS Config + regras gerenciadas mapeadas ao PCI DSS v4.0.1
# (mapeamento indicativo: ver docs/PCI-DSS-MAPPING.md)
###############################################################################

locals {
  config_rules = {
    # --- Rede (Req. 1) ---
    vpc-default-sg-closed     = { id = "VPC_DEFAULT_SECURITY_GROUP_CLOSED", params = "", pci = "1.2.5" }
    vpc-flow-logs-enabled     = { id = "VPC_FLOW_LOGS_ENABLED", params = "", pci = "10.2.1" }
    incoming-ssh-disabled     = { id = "INCOMING_SSH_DISABLED", params = "", pci = "1.4.2" }
    rds-no-public-access      = { id = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK", params = "", pci = "1.4.2" }
    s3-level-public-prohibit  = { id = "S3_BUCKET_LEVEL_PUBLIC_ACCESS_PROHIBITED", params = "", pci = "1.4.2" }
    s3-public-read-prohibited = { id = "S3_BUCKET_PUBLIC_READ_PROHIBITED", params = "", pci = "1.4.2" }

    # --- Criptografia em repouso (Req. 3) ---
    rds-storage-encrypted    = { id = "RDS_STORAGE_ENCRYPTED", params = "", pci = "3.5.1" }
    encrypted-volumes        = { id = "ENCRYPTED_VOLUMES", params = "", pci = "3.5.1" }
    s3-sse-enabled           = { id = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED", params = "", pci = "3.5.1" }
    redis-at-rest            = { id = "ELASTICACHE_REPL_GRP_ENCRYPTED_AT_REST", params = "", pci = "3.5.1" }
    cwl-group-encrypted      = { id = "CLOUDWATCH_LOG_GROUP_ENCRYPTED", params = "", pci = "3.5.1" }
    kms-key-rotation         = { id = "CMK_BACKING_KEY_ROTATION_ENABLED", params = "", pci = "3.7.4" }
    kms-not-pending-deletion = { id = "KMS_CMK_NOT_SCHEDULED_FOR_DELETION", params = "", pci = "3.7.x" }

    # --- Criptografia em trânsito (Req. 4) ---
    s3-ssl-only      = { id = "S3_BUCKET_SSL_REQUESTS_ONLY", params = "", pci = "4.2.1" }
    redis-in-transit = { id = "ELASTICACHE_REPL_GRP_ENCRYPTED_IN_TRANSIT", params = "", pci = "4.2.1" }
    elb-https-only   = { id = "ELB_TLS_HTTPS_LISTENERS_ONLY", params = "", pci = "4.2.1" }

    # --- Vulnerabilidades / aplicações públicas (Req. 6) ---
    ecr-scan-enabled = { id = "ECR_PRIVATE_IMAGE_SCANNING_ENABLED", params = "", pci = "6.3.1" }
    alb-waf-enabled  = { id = "ALB_WAF_ENABLED", params = "", pci = "6.4.2" }

    # --- Identidade e acesso (Req. 7 / 8) ---
    iam-password-policy = {
      id = "IAM_PASSWORD_POLICY"
      params = jsonencode({
        RequireUppercaseCharacters = "true"
        RequireLowercaseCharacters = "true"
        RequireSymbols             = "true"
        RequireNumbers             = "true"
        MinimumPasswordLength      = "14"
        PasswordReusePrevention    = "24"
        MaxPasswordAge             = "90"
      })
      pci = "8.3.6"
    }
    root-mfa             = { id = "ROOT_ACCOUNT_MFA_ENABLED", params = "", pci = "8.4.1" }
    root-no-access-key   = { id = "IAM_ROOT_ACCESS_KEY_CHECK", params = "", pci = "7.2.x" }
    iam-user-console-mfa = { id = "MFA_ENABLED_FOR_IAM_CONSOLE_ACCESS", params = "", pci = "8.4.2" }
    iam-no-admin-policy  = { id = "IAM_POLICY_NO_STATEMENTS_WITH_ADMIN_ACCESS", params = "", pci = "7.2.2" }

    # --- Logging e monitoramento (Req. 10) ---
    cloudtrail-enabled    = { id = "CLOUD_TRAIL_ENABLED", params = "", pci = "10.2.1" }
    cloudtrail-encrypted  = { id = "CLOUD_TRAIL_ENCRYPTION_ENABLED", params = "", pci = "10.3.2" }
    cloudtrail-validation = { id = "CLOUD_TRAIL_LOG_FILE_VALIDATION_ENABLED", params = "", pci = "10.3.4" }
    cloudtrail-to-cwl     = { id = "CLOUD_TRAIL_CLOUD_WATCH_LOGS_ENABLED", params = "", pci = "10.4.1" }
    cwl-retention-365     = { id = "CW_LOGGROUP_RETENTION_PERIOD_CHECK", params = jsonencode({ MinRetentionTime = "365" }), pci = "10.5.1" }
    rds-logging-enabled   = { id = "RDS_LOGGING_ENABLED", params = "", pci = "10.2.1" }
    elb-logging-enabled   = { id = "ELB_LOGGING_ENABLED", params = "", pci = "10.2.1" }

    # --- Detecção (Req. 11) e resiliência (Req. 12/WAF Reliability) ---
    guardduty-enabled       = { id = "GUARDDUTY_ENABLED_CENTRALIZED", params = "", pci = "11.5.1" }
    securityhub-enabled     = { id = "SECURITYHUB_ENABLED", params = "", pci = "11.5.x" }
    rds-multi-az            = { id = "RDS_MULTI_AZ_SUPPORT", params = "", pci = "12.10.x" }
    rds-deletion-protection = { id = "RDS_INSTANCE_DELETION_PROTECTION_ENABLED", params = "", pci = "12.10.x" }
    elb-deletion-protection = { id = "ELB_DELETION_PROTECTION_ENABLED", params = "", pci = "12.10.x" }
    redis-auto-failover     = { id = "ELASTICACHE_REPL_GRP_AUTO_FAILOVER_ENABLED", params = "", pci = "12.10.x" }
  }
}

data "aws_iam_policy_document" "config_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

data "aws_iam_policy_document" "config_delivery" {
  count = var.enable_config ? 1 : 0

  statement {
    effect    = "Allow"
    actions   = ["s3:PutObject", "s3:PutObjectAcl"]
    resources = ["${aws_s3_bucket.audit[0].arn}/config/AWSLogs/${var.account_id}/Config/*"]

    condition {
      test     = "StringLike"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }

  statement {
    effect    = "Allow"
    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.audit[0].arn]
  }

  dynamic "statement" {
    for_each = var.create_cmk ? [1] : []

    content {
      effect    = "Allow"
      actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
      resources = [aws_kms_key.this["audit"].arn]
    }
  }
}

resource "aws_iam_role" "config" {
  count = var.enable_config ? 1 : 0

  name               = "${var.name}-config-recorder"
  assume_role_policy = data.aws_iam_policy_document.config_assume.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "config_managed" {
  count = var.enable_config ? 1 : 0

  role       = aws_iam_role.config[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

resource "aws_iam_role_policy" "config_delivery" {
  count = var.enable_config ? 1 : 0

  name   = "deliver-to-audit-bucket"
  role   = aws_iam_role.config[0].id
  policy = data.aws_iam_policy_document.config_delivery[0].json
}

resource "aws_config_configuration_recorder" "this" {
  count = var.enable_config ? 1 : 0

  name     = "${var.name}-recorder"
  role_arn = aws_iam_role.config[0].arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }
}

resource "aws_config_delivery_channel" "this" {
  count = var.enable_config ? 1 : 0

  name           = "${var.name}-channel"
  s3_bucket_name = aws_s3_bucket.audit[0].id
  s3_key_prefix  = "config"

  snapshot_delivery_properties {
    delivery_frequency = "TwentyFour_Hours"
  }

  depends_on = [aws_config_configuration_recorder.this, aws_s3_bucket_policy.audit]
}

resource "aws_config_configuration_recorder_status" "this" {
  count = var.enable_config ? 1 : 0

  name       = aws_config_configuration_recorder.this[0].name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.this]
}

resource "aws_config_config_rule" "managed" {
  for_each = var.enable_config ? local.config_rules : {}

  name        = "${var.name}-${each.key}"
  description = "PCI DSS v4.0.1 ${each.value.pci} (mapeamento indicativo)"

  source {
    owner             = "AWS"
    source_identifier = each.value.id
  }

  input_parameters = each.value.params == "" ? null : each.value.params

  tags = merge(var.tags, { PCIRequirement = each.value.pci })

  depends_on = [aws_config_configuration_recorder_status.this]
}
