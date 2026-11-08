output "vpc_id" {
  value = aws_vpc.this.id
}

output "vpc_cidr" {
  value = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  value = aws_subnet.app[*].id
}

output "data_subnet_ids" {
  value = aws_subnet.data[*].id
}

output "nat_public_ips" {
  description = "IPs de saída (útil para allowlists de parceiros/adquirentes)."
  value       = aws_eip.nat[*].public_ip
}

output "posture" {
  description = "Resumo de postura de segurança da rede (usado em testes e evidências)."
  value = {
    flow_logs     = length(aws_flow_log.this) > 0
    data_nacl     = length(aws_network_acl.data) > 0
    nat_gateways  = length(aws_nat_gateway.this)
    vpc_endpoints = length(aws_vpc_endpoint.interface)
  }
}

# Prefix list gerenciada da AWS para acesso ao S3 via Gateway Endpoint
output "s3_prefix_list_id" {
  description = "Prefix list gerenciada da AWS para o S3."
  value       = var.enable_vpc_endpoints ? aws_vpc_endpoint.s3[0].prefix_list_id : null
}
