# Executar:
#   terraform -chdir=stack test -filter=tests/s2_intermediate.tftest.hcl -var-file=../profiles/s2-intermediate.tfvars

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

run "intermediate_has_preventive_controls_only" {
  command = plan

  assert {
    condition     = output.audit_bucket_count == 1
    error_message = "S2 deve criar bucket de auditoria para o CloudTrail."
  }



  assert {
    condition     = output.security_posture.edge.waf == true && output.security_posture.data.rds_force_tls == true
    error_message = "S2 deve ter WAF e TLS obrigatorio no banco."
  }
  assert {
    condition     = output.security_posture.baseline.cloudtrail == true && output.security_posture.baseline.guardduty == true
    error_message = "S2 deve ter CloudTrail e GuardDuty."
  }
  assert {
    condition     = output.security_posture.baseline.config == false && output.security_posture.baseline.securityhub == false
    error_message = "S2 nao inclui Config/Security Hub (diferencial do S3)."
  }
  assert {
    condition     = output.security_posture.data.rds_multi_az == false
    error_message = "S2 nao inclui Multi-AZ."
  }
}
