###############################################################################
# Application Load Balancers
#   público : internet -> 443 apenas  (checkout-gateway, payments-api)
#   interno : somente CIDRs administrativos (admin-api, query-api)
# Listeners respondem 404 por padrão; as regras por host ficam no módulo workload.
###############################################################################

# ----------------------------- Security groups -------------------------------
resource "aws_security_group" "public_alb" {
  name        = "${var.name}-alb-public-sg"
  description = "ALB publico: somente HTTPS 443 da internet"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-alb-public-sg" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v4" {
  security_group_id = aws_security_group.public_alb.id
  description       = "HTTPS da internet (IPv4)"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v6" {
  security_group_id = aws_security_group.public_alb.id
  description       = "HTTPS da internet (IPv6)"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv6         = "::/0"
}

resource "aws_security_group" "internal_alb" {
  name        = "${var.name}-alb-internal-sg"
  description = "ALB interno: HTTPS somente dos CIDRs administrativos"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-alb-internal-sg" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "internal_alb_https" {
  for_each = toset(var.admin_cidrs)

  security_group_id = aws_security_group.internal_alb.id
  description       = "HTTPS administrativo"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = each.value
}

# As regras de EGRESS dos ALBs (ALB -> tarefas ECS) são criadas no módulo workload,
# referenciando o SG de cada serviço (menor privilégio, sem 0.0.0.0/0).

# ----------------------------- Bucket de access logs -------------------------
data "aws_elb_service_account" "this" {}

resource "aws_s3_bucket" "alb_logs" {
  #checkov:skip=CKV_AWS_145:Access logs de ALB so suportam SSE-S3 (AES256); SSE-KMS nao e aceito pelo servico (ver docs/LIMITATIONS.md).
  #checkov:skip=CKV_AWS_18:Bucket de logs; logging de acesso recursivo nao se aplica.
  #checkov:skip=CKV_AWS_144:Replicacao cross-region fora do escopo do laboratorio.
  #checkov:skip=CKV2_AWS_62:Notificacoes de evento nao necessarias.
  count = var.enable_access_logs ? 1 : 0

  bucket = "${var.name}-alb-logs-${var.account_id}"

  tags = merge(var.tags, { Name = "${var.name}-alb-logs", Purpose = "alb-access-logs" })
}

resource "aws_s3_bucket_ownership_controls" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket = aws_s3_bucket.alb_logs[0].id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket                  = aws_s3_bucket.alb_logs[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket = aws_s3_bucket.alb_logs[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket = aws_s3_bucket.alb_logs[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket = aws_s3_bucket.alb_logs[0].id

  rule {
    id     = "retention"
    status = "Enabled"

    filter {}

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = var.access_logs_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = var.access_logs_retention_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.alb_logs]
}

data "aws_iam_policy_document" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.alb_logs[0].arn, "${aws_s3_bucket.alb_logs[0].arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  statement {
    sid       = "AllowElbRegionalAccount"
    effect    = "Allow"
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.alb_logs[0].arn}/alb/AWSLogs/${var.account_id}/*"]

    principals {
      type        = "AWS"
      identifiers = [data.aws_elb_service_account.this.arn]
    }
  }

  statement {
    sid       = "AllowLogDeliveryService"
    effect    = "Allow"
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.alb_logs[0].arn}/alb/AWSLogs/${var.account_id}/*"]

    principals {
      type        = "Service"
      identifiers = ["logdelivery.elasticloadbalancing.amazonaws.com"]
    }
  }
}

resource "aws_s3_bucket_policy" "alb_logs" {
  count = var.enable_access_logs ? 1 : 0

  bucket = aws_s3_bucket.alb_logs[0].id
  policy = data.aws_iam_policy_document.alb_logs[0].json

  depends_on = [aws_s3_bucket_public_access_block.alb_logs]
}

# ----------------------------- Load balancers --------------------------------
resource "aws_lb" "public" {
  name               = "${var.name}-public"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.public_alb.id]
  subnets            = var.public_subnet_ids

  drop_invalid_header_fields = true
  desync_mitigation_mode     = "strictest"
  enable_deletion_protection = var.enable_deletion_protection

  dynamic "access_logs" {
    for_each = var.enable_access_logs ? [1] : []

    content {
      bucket  = aws_s3_bucket.alb_logs[0].id
      prefix  = "alb"
      enabled = true
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-alb-public" })

  depends_on = [aws_s3_bucket_policy.alb_logs]
}

resource "aws_lb" "internal" {
  name               = "${var.name}-internal"
  load_balancer_type = "application"
  internal           = true
  security_groups    = [aws_security_group.internal_alb.id]
  subnets            = var.internal_subnet_ids

  drop_invalid_header_fields = true
  desync_mitigation_mode     = "strictest"
  enable_deletion_protection = var.enable_deletion_protection

  dynamic "access_logs" {
    for_each = var.enable_access_logs ? [1] : []

    content {
      bucket  = aws_s3_bucket.alb_logs[0].id
      prefix  = "alb"
      enabled = true
    }
  }

  tags = merge(var.tags, { Name = "${var.name}-alb-internal" })

  depends_on = [aws_s3_bucket_policy.alb_logs]
}

# Somente HTTPS. Nao ha listener 80: reduz superficie e evita regra 0.0.0.0/0 na porta 80.
resource "aws_lb_listener" "public_https" {
  load_balancer_arn = aws_lb.public.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = aws_acm_certificate_validation.this.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}

resource "aws_lb_listener" "internal_https" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = aws_acm_certificate_validation.this.certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}
