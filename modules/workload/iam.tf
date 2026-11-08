###############################################################################
# IAM por serviço (PCI DSS 7.2.x / 7.2.5 - menor privilégio)
#   execution role: puxar imagem do SEU repositório, escrever no SEU log group,
#                   ler SOMENTE os segredos do serviço (+ kms:Decrypt)
#   task role     : identidade da aplicação; sem permissões por padrão
###############################################################################

data "aws_iam_policy_document" "ecs_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

data "aws_iam_policy_document" "execution" {
  #checkov:skip=CKV_AWS_356:ecr:GetAuthorizationToken nao suporta restricao de recurso (exige "*"), conforme documentacao AWS.
  #checkov:skip=CKV_AWS_111:Acoes de escrita limitadas a recursos especificos; GetAuthorizationToken exige "*".
  for_each = var.services

  statement {
    sid       = "EcrAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "EcrPullOwnRepository"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [aws_ecr_repository.svc[each.key].arn]
  }

  statement {
    sid       = "WriteOwnLogs"
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.svc[each.key].arn}:*"]
  }

  dynamic "statement" {
    for_each = length(local.service_secrets[each.key]) > 0 ? [1] : []

    content {
      sid       = "ReadOwnSecrets"
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue"]
      resources = distinct([for s in values(local.service_secrets[each.key]) : s.arn])
    }
  }

  dynamic "statement" {
    for_each = length(local.service_secrets[each.key]) > 0 && var.kms_secrets_key_arn != null ? [1] : []

    content {
      sid       = "DecryptSecrets"
      effect    = "Allow"
      actions   = ["kms:Decrypt"]
      resources = [var.kms_secrets_key_arn]
    }
  }
}

resource "aws_iam_role" "execution" {
  for_each = var.services

  name               = "${var.name}-${each.key}-exec"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json

  tags = var.tags
}

resource "aws_iam_role_policy" "execution" {
  for_each = var.services

  name   = "task-execution"
  role   = aws_iam_role.execution[each.key].id
  policy = data.aws_iam_policy_document.execution[each.key].json
}

resource "aws_iam_role" "task" {
  for_each = var.services

  name               = "${var.name}-${each.key}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json

  tags = var.tags
}
