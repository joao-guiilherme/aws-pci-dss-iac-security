# Variabilidade na contagem de verificacoes aprovadas do Checkov

## Contexto

- Ferramenta: Checkov 3.4.3.
- Cenario: S1 Baseline.
- Analise estatica do codigo Terraform, sem provisionamento AWS.
- Investigacao realizada em 08/11/2026.
- Commit de validacao posterior: `c4838fc`.

## Resultados das seis execucoes

| Execucao | Aprovados | Reprovados | Ignorados | SHA-256 do JSON |
|---|---:|---:|---:|---|
| 1 | 355 | 25 | 21 | `ba38e87e345a536837f8840ae151f988fff67d40fc4995fa45eb279c6799d5a8` |
| 2 | 355 | 25 | 21 | `fdf261f00d04652134e352364127ece3eebab3fea18d58fc2e11566a4bc1f314` |
| 3 | 372 | 25 | 21 | `8ee895abb8294373c617d564515f383df116fd17ec6abffbf3b0ff1f8af6fa84` |
| 4 | 372 | 25 | 21 | `1ddba3afb6582381abf85053750049258c922afdf1d9117b0e70c35a6f93cdd3` |
| 5 | 355 | 25 | 21 | `2b6f240fed585779d0130cf0f0feabd77201d7aba247e70ab1c35357a06bcbda` |
| 6 | 355 | 25 | 21 | `9cfa263f47a3f26ea0367220e40a96fa2a2071f37f02723ce496697b8368fa13` |

## Diferenca identificada

Foram identificadas 17 verificacoes aprovadas adicionais nas execucoes 3 e 4, em comparacao com as execucoes 1, 2, 5 e 6.

Todas estao associadas ao arquivo `modules/security-baseline/audit_bucket.tf`.

| Check | Recurso | Arquivo |
|---|---|---|
| `CKV_AWS_1` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_107` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_108` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_109` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_110` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_111` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_283` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_300` | `module.security_baseline.aws_s3_bucket_lifecycle_configuration.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_356` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_358` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_49` | `module.security_baseline.aws_iam_policy_document.audit_bucket` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_53` | `module.security_baseline.aws_s3_bucket_public_access_block.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_54` | `module.security_baseline.aws_s3_bucket_public_access_block.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_55` | `module.security_baseline.aws_s3_bucket_public_access_block.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_56` | `module.security_baseline.aws_s3_bucket_public_access_block.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_93` | `module.security_baseline.aws_s3_bucket.audit` | `/modules/security-baseline/audit_bucket.tf` |
| `CKV_AWS_93` | `module.security_baseline.aws_s3_bucket_policy.audit` | `/modules/security-baseline/audit_bucket.tf` |

## Condicao Terraform

O bucket de auditoria utiliza a expressao:

```hcl
create_audit_bucket = var.enable_cloudtrail || var.enable_config
```

Os recursos associados utilizam `count` condicionado a essa expressao.

| Cenario | CloudTrail | AWS Config | Instancias planejadas |
|---|---|---|---:|
| S1 | false | false | 0 |
| S2 | true | false | 1 |
| S3 | true | true | 1 |

## Validacao independente

Testes Terraform com providers simulados e `command = plan` validaram a quantidade de instancias do bucket:

- S1: 2 blocos de teste aprovados; bucket count = 0.
- S2: 1 bloco de teste aprovado; bucket count = 1.
- S3: 1 bloco de teste aprovado; bucket count = 1.

Esses testes nao executam `terraform apply` nem criam recursos AWS.

## Interpretacao e limitacoes

A variacao observada concentra-se em verificacoes aprovadas associadas a declaracoes de recursos condicionais do bucket de auditoria.

O resultado e compativel com diferencas na avaliacao estatica desses recursos, mas a causa interna do Checkov nao foi determinada.

Nao se pode concluir, apenas com essas contagens, que houve alteracao efetiva na postura de seguranca ou na conformidade PCI DSS.

As contagens de verificacoes devem ser interpretadas juntamente com os recursos planejados, os controles implementados, as falhas identificadas e as limitacoes de cada ferramenta.

## Evidencias originais

Diretorio local: `/tmp/tcc-checkov-investigation-y1xe8w5w`.

Os hashes SHA-256 apresentados acima permitem verificar a integridade dos relatorios originais enquanto estiverem preservados.
