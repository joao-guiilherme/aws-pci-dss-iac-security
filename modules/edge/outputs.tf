output "zone_id" {
  value = aws_route53_zone.this.zone_id
}

output "name_servers" {
  description = "Delegue estes NS no registrador do domínio para o ACM validar."
  value       = aws_route53_zone.this.name_servers
}

output "public_alb" {
  value = {
    arn          = aws_lb.public.arn
    dns_name     = aws_lb.public.dns_name
    zone_id      = aws_lb.public.zone_id
    sg_id        = aws_security_group.public_alb.id
    listener_arn = aws_lb_listener.public_https.arn
  }
}

output "internal_alb" {
  value = {
    arn          = aws_lb.internal.arn
    dns_name     = aws_lb.internal.dns_name
    zone_id      = aws_lb.internal.zone_id
    sg_id        = aws_security_group.internal_alb.id
    listener_arn = aws_lb_listener.internal_https.arn
  }
}

output "posture" {
  description = "Resumo de postura de segurança da borda (usado em testes e evidências)."
  value = {
    tls_policy               = aws_lb_listener.public_https.ssl_policy
    waf                      = length(aws_wafv2_web_acl_association.public) > 0
    access_logs              = var.enable_access_logs
    deletion_protection      = aws_lb.public.enable_deletion_protection
    drop_invalid_headers     = aws_lb.public.drop_invalid_header_fields
    http_listener            = false
    internal_alb_is_internal = aws_lb.internal.internal
  }
}
