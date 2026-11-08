# Testa as validacoes de variaveis (falhas esperadas).
#   terraform -chdir=stack test -filter=tests/validation.tftest.hcl -var-file=../profiles/s3-hardened.tfvars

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

run "rejects_unknown_scenario" {
  command = plan

  variables {
    scenario = "s9-inexistente"
  }

  expect_failures = [var.scenario]
}

run "rejects_invalid_log_retention" {
  command = plan

  variables {
    log_retention_days = 17
  }

  expect_failures = [var.log_retention_days]
}
