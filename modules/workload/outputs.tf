output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "service_urls" {
  value = { for k, s in var.services : k => "https://${s.subdomain}.${var.domain}" }
}

output "ecr_repositories" {
  value = { for k, r in aws_ecr_repository.svc : k => r.repository_url }
}

output "service_security_group_ids" {
  value = { for k, sg in aws_security_group.svc : k => sg.id }
}

output "posture" {
  description = "Resumo de postura de segurança do workload (usado em testes e evidências)."
  value = {
    services           = sort(keys(var.services))
    ecr_immutable      = alltrue([for r in aws_ecr_repository.svc : r.image_tag_mutability == "IMMUTABLE"])
    ecr_scan_on_push   = alltrue([for r in aws_ecr_repository.svc : r.image_scanning_configuration[0].scan_on_push])
    container_hardened = var.harden_containers
    container_insights = anytrue([
      for setting in aws_ecs_cluster.this.setting :
      setting.name == "containerInsights" && setting.value == "enabled"
    ])
    autoscaling        = length(aws_appautoscaling_target.svc) > 0
    exec_roles         = length(aws_iam_role.execution)
    public_ip_assigned = anytrue([for s in aws_ecs_service.svc : s.network_configuration[0].assign_public_ip])
  }
}
