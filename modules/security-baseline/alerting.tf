###############################################################################
# Alertas (PCI DSS 10.4.1.1 revisão automatizada de logs, 10.7 falhas de controles)
###############################################################################

locals {
  alerting_enabled = var.enable_alerting
  trail_alarms     = var.enable_alerting && var.enable_cloudtrail

  # Padrões de métricas sobre o CloudTrail (equivalentes aos controles CIS 4.x)
  metric_filters = {
    root-account-usage = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"
    unauthorized-api   = "{ ($.errorCode = \"*UnauthorizedOperation\") || ($.errorCode = \"AccessDenied*\") }"
    console-no-mfa     = "{ ($.eventName = \"ConsoleLogin\") && ($.additionalEventData.MFAUsed != \"Yes\") && ($.userIdentity.type = \"IAMUser\") && ($.responseElements.ConsoleLogin = \"Success\") }"
    iam-policy-change  = "{ ($.eventName = DeleteGroupPolicy) || ($.eventName = DeleteRolePolicy) || ($.eventName = DeleteUserPolicy) || ($.eventName = PutGroupPolicy) || ($.eventName = PutRolePolicy) || ($.eventName = PutUserPolicy) || ($.eventName = CreatePolicy) || ($.eventName = DeletePolicy) || ($.eventName = AttachRolePolicy) || ($.eventName = DetachRolePolicy) || ($.eventName = AttachUserPolicy) || ($.eventName = DetachUserPolicy) }"
    security-group-chg = "{ ($.eventName = AuthorizeSecurityGroupIngress) || ($.eventName = AuthorizeSecurityGroupEgress) || ($.eventName = RevokeSecurityGroupIngress) || ($.eventName = RevokeSecurityGroupEgress) || ($.eventName = CreateSecurityGroup) || ($.eventName = DeleteSecurityGroup) }"
    cloudtrail-config  = "{ ($.eventName = CreateTrail) || ($.eventName = UpdateTrail) || ($.eventName = DeleteTrail) || ($.eventName = StartLogging) || ($.eventName = StopLogging) }"
    kms-key-disable    = "{ ($.eventSource = kms.amazonaws.com) && (($.eventName = DisableKey) || ($.eventName = ScheduleKeyDeletion)) }"
  }
}

resource "aws_sns_topic" "alerts" {
  count = local.alerting_enabled ? 1 : 0

  name              = "${var.name}-security-alerts"
  kms_master_key_id = var.create_cmk ? aws_kms_key.this["alerts"].arn : null

  tags = var.tags
}

data "aws_iam_policy_document" "alerts_topic" {
  count = local.alerting_enabled ? 1 : 0

  statement {
    sid       = "AllowEventBridgeAndCloudWatch"
    effect    = "Allow"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alerts[0].arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com", "cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values = [
        "arn:aws:events:${var.region}:${var.account_id}:rule/${var.name}-*",
        "arn:aws:cloudwatch:${var.region}:${var.account_id}:alarm:${var.name}-*",
      ]
    }
  }
}

resource "aws_sns_topic_policy" "alerts" {
  count = local.alerting_enabled ? 1 : 0

  arn    = aws_sns_topic.alerts[0].arn
  policy = data.aws_iam_policy_document.alerts_topic[0].json
}

resource "aws_sns_topic_subscription" "email" {
  count = local.alerting_enabled && var.alert_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# ----------------------- EventBridge -> SNS ----------------------------------
locals {
  event_rules = {
    guardduty-high = jsonencode({
      source        = ["aws.guardduty"]
      "detail-type" = ["GuardDuty Finding"]
      detail        = { severity = [{ numeric = [">=", 7] }] }
    })
    securityhub-failed-high = jsonencode({
      source        = ["aws.securityhub"]
      "detail-type" = ["Security Hub Findings - Imported"]
      detail = {
        findings = {
          Severity   = { Label = ["CRITICAL", "HIGH"] }
          Compliance = { Status = ["FAILED"] }
          Workflow   = { Status = ["NEW"] }
        }
      }
    })
    config-noncompliant = jsonencode({
      source        = ["aws.config"]
      "detail-type" = ["Config Rules Compliance Change"]
      detail        = { newEvaluationResult = { complianceType = ["NON_COMPLIANT"] } }
    })
  }
}

resource "aws_cloudwatch_event_rule" "security" {
  for_each = local.alerting_enabled ? local.event_rules : {}

  name          = "${var.name}-${each.key}"
  description   = "Alerta de seguranca: ${each.key}"
  event_pattern = each.value

  tags = var.tags
}

resource "aws_cloudwatch_event_target" "security" {
  for_each = local.alerting_enabled ? local.event_rules : {}

  rule = aws_cloudwatch_event_rule.security[each.key].name
  arn  = aws_sns_topic.alerts[0].arn
}

# ----------------------- CloudTrail -> metric filters -> alarms --------------
resource "aws_cloudwatch_log_metric_filter" "trail" {
  for_each = local.trail_alarms ? local.metric_filters : {}

  name           = "${var.name}-${each.key}"
  log_group_name = aws_cloudwatch_log_group.trail[0].name
  pattern        = each.value

  metric_transformation {
    name      = each.key
    namespace = "${var.name}/Security"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "trail" {
  for_each = local.trail_alarms ? local.metric_filters : {}

  alarm_name          = "${var.name}-${each.key}"
  alarm_description   = "Deteccao de evento de seguranca: ${each.key}"
  namespace           = "${var.name}/Security"
  metric_name         = each.key
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts[0].arn]

  tags = var.tags

  depends_on = [aws_cloudwatch_log_metric_filter.trail]
}
