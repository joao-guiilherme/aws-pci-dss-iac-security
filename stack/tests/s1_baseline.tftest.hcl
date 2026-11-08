# Executar:
#   terraform -chdir=stack test -filter=tests/s1_baseline.tftest.hcl -var-file=../profiles/s1-baseline.tfvars
# Este teste documenta o COMPORTAMENTO ESPERADO do baseline (controles ausentes),
# garantindo que a diferenca entre cenarios seja reprodutivel.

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

run "baseline_has_no_optional_controls" {

  assert {
    condition     = output.security_posture.data.rds_force_tls == false
    error_message = "S1 nao deve exigir TLS via parametro rds.force_ssl."
  }

  command = plan

  assert {
    condition     = output.audit_bucket_count == 0
    error_message = "S1 nao deve criar bucket de auditoria quando CloudTrail e Config estao desabilitados."
  }



  assert {
    condition     = output.security_posture.data.rds_multi_az == false && output.security_posture.data.rds_replica == false
    error_message = "Baseline nao deve ter Multi-AZ nem replica."
  }
  assert {
    condition     = output.security_posture.edge.waf == false
    error_message = "Baseline nao deve ter WAF."
  }
  assert {
    condition     = output.security_posture.network.flow_logs == false
    error_message = "Baseline nao deve ter flow logs."
  }
  assert {
    condition     = alltrue([for k, v in output.security_posture.baseline : v == false])
    error_message = "Baseline nao deve habilitar nenhum servico de seguranca de conta."
  }
  assert {
    condition     = output.security_posture.log_retention_days < 365
    error_message = "Baseline usa retencao curta (nao conforme PCI DSS 10.5.1)."
  }
}

# Controles que SEMPRE valem, mesmo no baseline (design seguro por padrao)
run "baseline_still_never_public" {
  command = plan

  assert {
    condition     = output.security_posture.data.rds_publicly_accessible == false
    error_message = "RDS nunca deve ser publico, em nenhum cenario."
  }
  assert {
    condition     = output.security_posture.data.rds_storage_encrypted == true
    error_message = "RDS sempre criptografado, em nenhum cenario ha excecao."
  }
  assert {
    condition     = output.security_posture.workload.public_ip_assigned == false
    error_message = "Tarefas nunca recebem IP publico."
  }
}
