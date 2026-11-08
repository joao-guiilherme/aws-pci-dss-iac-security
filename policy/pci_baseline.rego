# Políticas OPA/Conftest sobre o JSON do plan do Terraform.
#   terraform -chdir=stack plan -var-file=../profiles/s3-hardened.tfvars -out=tfplan
#   terraform -chdir=stack show -json tfplan > plan.json
#   conftest test plan.json -p policy
# Cada regra cita o requisito PCI DSS v4.0.1 (mapeamento indicativo).
package main

import rego.v1

planned(type) := [rc |
	some rc in input.resource_changes
	rc.type == type
	rc.mode == "managed"
	rc.change.actions != ["delete"]
]

as_array(x) := x if is_array(x)

as_array(x) := [x] if not is_array(x)

# ---------------------------------------------------------------- Req. 3 / 4
deny contains msg if {
	some rc in planned("aws_db_instance")
	rc.change.after.storage_encrypted != true
	msg := sprintf("[PCI 3.5.1] %s: RDS sem criptografia em repouso", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_db_instance")
	rc.change.after.publicly_accessible == true
	msg := sprintf("[PCI 1.4.2] %s: RDS publicamente acessivel", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_kms_key")
	rc.change.after.enable_key_rotation != true
	msg := sprintf("[PCI 3.7.4] %s: CMK sem rotacao automatica", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_elasticache_replication_group")
	rc.change.after.transit_encryption_enabled != true
	msg := sprintf("[PCI 4.2.1] %s: Redis sem TLS em transito", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_lb_listener")
	rc.change.after.protocol == "HTTP"
	not rc.change.after.default_action[0].type == "redirect"
	msg := sprintf("[PCI 4.2.1] %s: listener HTTP sem redirect para HTTPS", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_lb_listener")
	rc.change.after.protocol == "HTTPS"
	not regex.match(`TLS13|TLS-1-2|FS-1-2`, rc.change.after.ssl_policy)
	msg := sprintf("[PCI 4.2.1] %s: politica TLS permite protocolos < TLS 1.2 (%s)", [rc.address, rc.change.after.ssl_policy])
}

# ---------------------------------------------------------------- Req. 1
deny contains msg if {
	some rc in planned("aws_vpc_security_group_ingress_rule")
	rc.change.after.cidr_ipv4 == "0.0.0.0/0"
	rc.change.after.from_port != 443
	msg := sprintf("[PCI 1.4.2] %s: ingress 0.0.0.0/0 em porta diferente de 443", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_vpc_security_group_ingress_rule")
	rc.change.after.cidr_ipv6 == "::/0"
	rc.change.after.from_port != 443
	msg := sprintf("[PCI 1.4.2] %s: ingress ::/0 em porta diferente de 443", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_vpc_security_group_egress_rule")
	rc.change.after.ip_protocol == "-1"
	rc.change.after.cidr_ipv4 == "0.0.0.0/0"
	msg := sprintf("[PCI 1.3.2] %s: egress irrestrito (todos os protocolos para 0.0.0.0/0)", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_ecs_service")
	rc.change.after.network_configuration[0].assign_public_ip == true
	msg := sprintf("[PCI 1.4.1] %s: tarefa ECS com IP publico", [rc.address])
}

# ---------------------------------------------------------------- Req. 6
deny contains msg if {
	some rc in planned("aws_ecr_repository")
	rc.change.after.image_tag_mutability != "IMMUTABLE"
	msg := sprintf("[PCI 6.3.2] %s: repositorio ECR com tags mutaveis", [rc.address])
}

deny contains msg if {
	some rc in planned("aws_ecr_repository")
	rc.change.after.image_scanning_configuration[0].scan_on_push != true
	msg := sprintf("[PCI 6.3.1] %s: ECR sem scan on push", [rc.address])
}

# ---------------------------------------------------------------- Req. 7 / 8
# Observacao: policies montadas com aws_iam_policy_document dependem de ARNs
# "known after apply"; nesses casos o JSON esta ausente do plan e a regra nao
# se aplica (limitacao documentada). Checkov cobre o codigo-fonte estatico.
deny contains msg if {
	some rc in array.concat(planned("aws_iam_role_policy"), planned("aws_iam_policy"))
	is_string(rc.change.after.policy)
	doc := json.unmarshal(rc.change.after.policy)
	some st in as_array(doc.Statement)
	st.Effect == "Allow"
	"*" in as_array(st.Action)
	"*" in as_array(st.Resource)
	msg := sprintf("[PCI 7.2.2] %s: policy IAM com Action:* e Resource:*", [rc.address])
}

# ---------------------------------------------------------------- Req. 10
warn contains msg if {
	some rc in planned("aws_cloudwatch_log_group")
	not rc.change.after.retention_in_days >= 365
	msg := sprintf("[PCI 10.5.1] %s: retencao < 365 dias", [rc.address])
}

warn contains msg if {
	some rc in planned("aws_cloudwatch_log_group")
	rc.change.after.kms_key_id == null
	msg := sprintf("[PCI 3.5.1] %s: log group sem CMK", [rc.address])
}

warn contains msg if {
	some rc in planned("aws_db_instance")
	rc.change.after.multi_az != true
	rc.change.after.replicate_source_db == null
	msg := sprintf("[WAF Reliability] %s: RDS primario sem Multi-AZ", [rc.address])
}

warn contains msg if {
	some rc in planned("aws_lb")
	rc.change.after.enable_deletion_protection != true
	msg := sprintf("[WAF Reliability] %s: ALB sem protecao contra delecao", [rc.address])
}
