provider "aws" {
  region = var.aws_region

  # Guardrail: impede apply na conta errada
  allowed_account_ids = length(var.allowed_account_ids) > 0 ? var.allowed_account_ids : null

  default_tags {
    tags = local.tags
  }
}
