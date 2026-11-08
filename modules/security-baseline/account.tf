###############################################################################
# Hardening em nível de conta (PCI DSS 8.3.x, 1.4, 3.5.1)
###############################################################################

# PCI DSS 8.3.6 (12+ caracteres) e 8.3.9 (troca a cada 90 dias se só senha)
resource "aws_iam_account_password_policy" "this" {
  count = var.enable_account_hardening ? 1 : 0

  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 24
}

resource "aws_s3_account_public_access_block" "this" {
  count = var.enable_account_hardening ? 1 : 0

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ebs_encryption_by_default" "this" {
  count = var.enable_account_hardening ? 1 : 0

  enabled = true
}

resource "aws_ebs_default_kms_key" "this" {
  count = var.enable_account_hardening && var.create_cmk ? 1 : 0

  key_arn    = aws_kms_key.this["data"].arn
  depends_on = [aws_ebs_encryption_by_default.this]
}

resource "aws_accessanalyzer_analyzer" "this" {
  count = var.enable_access_analyzer ? 1 : 0

  analyzer_name = "${var.name}-account-analyzer"
  type          = "ACCOUNT"

  tags = var.tags
}
