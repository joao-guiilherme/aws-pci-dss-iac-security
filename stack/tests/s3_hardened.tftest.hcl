# Executar:
#   terraform -chdir=stack init -backend=false
#   terraform -chdir=stack test -filter=tests/s3_hardened.tftest.hcl -var-file=../profiles/s3-hardened.tfvars
# Usa providers "mock": NAO precisa de credenciais AWS nem cria recursos.

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:GetObject\",\"Resource\":\"*\"}]}"
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_elb_service_account" {
    defaults = {
      arn = "arn:aws:iam::507241528517:root"
    }
  }
}

mock_provider "random" {}

run "hardened_controls_are_planned" {
  command = plan

  assert {
    condition     = output.audit_bucket_count == 1
    error_message = "S3 deve criar bucket de auditoria para CloudTrail e Config."
  }



  # --- Protecao dos logs de auditoria (PCI DSS 10.5) ---
  assert {
    condition     = module.security_baseline.audit_object_lock.enabled == true
    error_message = "S3 Hardened deve habilitar Object Lock no bucket de auditoria."
  }

  assert {
    condition     = module.security_baseline.audit_object_lock.mode == "COMPLIANCE"
    error_message = "Object Lock deve utilizar o modo COMPLIANCE."
  }

  assert {
    condition     = module.security_baseline.audit_object_lock.retention_days == 400
    error_message = "Object Lock deve proteger os registros por pelo menos 365 dias."
  }

  # --- Dados (PCI DSS 3.5.1 / 4.2.1 / 8.3 / 12.10) ---
  assert {
    condition     = output.security_posture.data.rds_storage_encrypted == true
    error_message = "RDS deve ter criptografia em repouso."
  }
  assert {
    condition     = output.security_posture.data.rds_publicly_accessible == false
    error_message = "RDS nao pode ser publico."
  }
  assert {
    condition     = output.security_posture.data.rds_multi_az == true
    error_message = "Cenario hardened exige RDS Multi-AZ."
  }
  assert {
    condition     = output.security_posture.data.rds_deletion_protection == true
    error_message = "Protecao contra delecao deve estar ativa."
  }
  assert {
    condition     = output.security_posture.data.rds_backup_retention_days >= 35
    error_message = "Backups devem ser retidos por 35 dias."
  }
  assert {
    condition     = output.security_posture.data.rds_managed_secret == true
    error_message = "Senha mestre deve ser gerenciada pelo RDS (Secrets Manager), fora do state."
  }
  assert {
    condition     = output.security_posture.baseline.cmk == true && output.security_posture.data.rds_force_tls == true
    error_message = "CMK e TLS obrigatorio devem estar habilitados."
  }

  # --- Verificacoes adicionais do RDS Hardened ---
  assert {
    condition     = output.security_posture.data.rds_replica == true
    error_message = "S3 Hardened deve possuir replica de leitura."
  }

  assert {
    condition     = output.security_posture.data.rds_replica_multi_az == true
    error_message = "Replica RDS deve utilizar Multi-AZ no S3."
  }

  assert {
    condition     = output.security_posture.data.rds_replica_public == false
    error_message = "Replica RDS nao pode ser publicamente acessivel."
  }

  # --- Borda (PCI DSS 4.2.1 / 6.4.2 / 10.2) ---
  assert {
    condition     = output.security_posture.edge.waf == true
    error_message = "WAF deve estar associado ao ALB publico."
  }
  assert {
    condition     = can(regex("TLS13|TLS-1-2|FS-1-2", output.security_posture.edge.tls_policy))
    error_message = "Politica TLS deve exigir TLS 1.2 ou superior."
  }
  assert {
    condition     = output.security_posture.edge.http_listener == false && output.security_posture.edge.internal_alb_is_internal == true
    error_message = "Sem listener HTTP e ALB administrativo deve ser interno."
  }
  assert {
    condition     = output.security_posture.edge.drop_invalid_headers == true && output.security_posture.edge.access_logs == true
    error_message = "ALB deve descartar headers invalidos e gravar access logs."
  }

  # --- Rede (PCI DSS 1.x / 10.2.1) ---
  assert {
    condition     = output.security_posture.network.flow_logs == true && output.security_posture.network.data_nacl == true
    error_message = "Flow logs e NACL da camada de dados devem existir."
  }
  assert {
    condition     = output.security_posture.network.nat_gateways == 2
    error_message = "Um NAT por AZ no cenario hardened."
  }

  # --- Workload (PCI DSS 6.3 / 7.2) ---
  assert {
    condition     = output.security_posture.workload.ecr_immutable && output.security_posture.workload.ecr_scan_on_push
    error_message = "ECR deve ser imutavel e com scan on push."
  }
  assert {
    condition     = output.security_posture.workload.exec_roles == length(output.security_posture.workload.services)
    error_message = "Cada servico deve ter sua propria execution role (menor privilegio)."
  }
  assert {
    condition     = output.security_posture.workload.public_ip_assigned == false
    error_message = "Tarefas nao podem receber IP publico."
  }
  assert {
    condition     = output.security_posture.workload.container_insights == true
    error_message = "Container Insights deve estar habilitado no cluster ECS do S3."
  }

  # --- Baseline de seguranca da conta (PCI DSS 10 / 11) ---
  assert {
    condition = alltrue([
      output.security_posture.baseline.cmk,
      output.security_posture.baseline.cloudtrail,
      output.security_posture.baseline.config,
      output.security_posture.baseline.guardduty,
      output.security_posture.baseline.securityhub,
      output.security_posture.baseline.alerting,
    ])
    error_message = "Todos os servicos de deteccao devem estar habilitados."
  }
  assert {
    condition     = output.security_posture.log_retention_days >= 365
    error_message = "Retencao de logs deve ser >= 365 dias (PCI DSS 10.5.1)."
  }
}
