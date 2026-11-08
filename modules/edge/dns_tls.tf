###############################################################################
# DNS + certificado TLS (PCI DSS 4.2.1)
###############################################################################

resource "aws_route53_zone" "this" {
  #checkov:skip=CKV2_AWS_38:DNSSEC exige KMS assimetrica em us-east-1 e cadeia de confianca no registrador; fora do escopo (docs/LIMITATIONS.md).
  #checkov:skip=CKV2_AWS_39:Query logging de zona exige log group em us-east-1; fora do escopo do laboratorio.
  name = var.domain

  tags = merge(var.tags, { Name = "zone-${var.domain}" })
}

resource "aws_acm_certificate" "this" {
  domain_name               = var.domain
  subject_alternative_names = ["*.${var.domain}"]
  validation_method         = "DNS"

  tags = merge(var.tags, { Name = "cert-${var.domain}" })

  lifecycle {
    create_before_destroy = true
  }
}

# for_each estático (chaves conhecidas no plan) + lookup nos valores computados
resource "aws_route53_record" "cert_validation" {
  for_each = toset([var.domain, "*.${var.domain}"])

  zone_id         = aws_route53_zone.this.zone_id
  allow_overwrite = true
  ttl             = 60
  name            = [for dvo in aws_acm_certificate.this.domain_validation_options : dvo.resource_record_name if dvo.domain_name == each.key][0]
  type            = [for dvo in aws_acm_certificate.this.domain_validation_options : dvo.resource_record_type if dvo.domain_name == each.key][0]
  records         = [[for dvo in aws_acm_certificate.this.domain_validation_options : dvo.resource_record_value if dvo.domain_name == each.key][0]]
}

resource "aws_acm_certificate_validation" "this" {
  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}
