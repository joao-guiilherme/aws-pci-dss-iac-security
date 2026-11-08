###############################################################################
# Secrets Manager (PCI DSS 3.6, 3.7, 8.6.2 - sem segredos em codigo)
#  - senha do RDS: gerenciada pelo proprio RDS (ver rds.tf)
#  - token do Redis: gerado aqui (LIMITACAO: valor transita pelo state criptografado)
#  - segredos de aplicacao: somente o "container"; valores via CLI/CI, fora do state
###############################################################################

resource "aws_secretsmanager_secret" "redis_auth" {
  #checkov:skip=CKV2_AWS_57:Rotacao do token Redis e manual (ElastiCache nao suporta rotacao nativa via Secrets Manager). Ver docs/LIMITATIONS.md.
  name                    = "${var.name}/redis/auth-token"
  description             = "Token AUTH do ElastiCache Redis"
  kms_key_id              = var.kms_secrets_key_arn
  recovery_window_in_days = var.secret_recovery_days

  tags = var.tags
}

resource "aws_secretsmanager_secret_version" "redis_auth" {
  secret_id     = aws_secretsmanager_secret.redis_auth.id
  secret_string = random_password.redis.result
}

resource "aws_secretsmanager_secret" "app" {
  #checkov:skip=CKV2_AWS_57:Chaves criptograficas de aplicacao (JWT/AES) seguem ciclo de rotacao proprio da aplicacao (PCI DSS 3.7.4).
  for_each = toset(var.app_secret_names)

  name                    = "${var.name}/app/${each.key}"
  description             = "Segredo de aplicacao ${each.key} (valor definido fora do Terraform)"
  kms_key_id              = var.kms_secrets_key_arn
  recovery_window_in_days = var.secret_recovery_days

  tags = var.tags
}
