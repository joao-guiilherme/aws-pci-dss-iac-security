###############################################################################
# ECR: imagens imutáveis, criptografadas e com scan (PCI DSS 6.3.1 / 6.3.2)
###############################################################################

resource "aws_ecr_repository" "svc" {
  for_each = var.services

  name                 = "${var.name}/${each.key}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = var.kms_data_key_arn == null ? "AES256" : "KMS"
    kms_key         = var.kms_data_key_arn
  }

  tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
}

resource "aws_ecr_lifecycle_policy" "svc" {
  for_each = var.services

  repository = aws_ecr_repository.svc[each.key].name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Manter as 30 imagens mais recentes"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 30
      }
      action = { type = "expire" }
    }]
  })
}
