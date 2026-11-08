terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.90, < 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Backend parcial: bucket/região/chave são passados no `terraform init`
  # (-backend-config). Lock nativo em S3 (use_lockfile) exige Terraform >= 1.10.
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}
