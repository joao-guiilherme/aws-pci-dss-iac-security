# Análise crítica dos achados residuais — S3 Hardened

## Escopo

Esta análise considera os achados estáticos do Checkov e Trivy para o cenário S3 Hardened. Não houve implantação dos recursos na AWS. As classificações são preliminares e dependem de validação técnica e normativa.

## Síntese quantitativa

- Ocorrências totais: 15
- Checkov: 10
- Trivy: 5

## Classificações preliminares

- COBERTURA NÃO COMPROVADA: 1
- LACUNA DE LOGGING: 3
- POSSÍVEL LIMITAÇÃO ESTÁTICA: 3
- RESTRIÇÃO ARQUITETURAL A VALIDAR: 1
- REVISÃO DE CONTEXTO: 6
- RISCO ARQUITETURAL RESIDUAL: 1

## Análise individual

### 1. Checkov — CKV2_AWS_3

**Recurso:** `module.security_baseline.aws_guardduty_detector.this[0]`

**Arquivo:** `/modules/security-baseline/detection.tf`

**Classificação preliminar:** COBERTURA NÃO COMPROVADA

**Justificativa:** GuardDuty está habilitado declarativamente.

**Limitação:** Habilitação local não comprova cobertura organizacional ou regional.

**Validação:** PENDENTE

### 2. Checkov — CKV2_AWS_69

**Recurso:** `module.data.aws_db_instance.primary`

**Arquivo:** `/modules/data/rds.tf`

**Classificação preliminar:** POSSÍVEL LIMITAÇÃO ESTÁTICA

**Justificativa:** RDS referencia parameter group com rds.force_ssl condicionado à variável habilitada no S3.

**Limitação:** Verificar associação e valor resolvido do parâmetro.

**Validação:** PENDENTE

### 3. Checkov — CKV2_AWS_69

**Recurso:** `module.data.aws_db_instance.replica[0]`

**Arquivo:** `/modules/data/rds.tf`

**Classificação preliminar:** POSSÍVEL LIMITAÇÃO ESTÁTICA

**Justificativa:** RDS referencia parameter group com rds.force_ssl condicionado à variável habilitada no S3.

**Limitação:** Verificar associação e valor resolvido do parâmetro.

**Validação:** PENDENTE

### 4. Checkov — CKV_AWS_109

**Recurso:** `aws_iam_policy_document.state_kms`

**Arquivo:** `/bootstrap/main.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 5. Checkov — CKV_AWS_109

**Recurso:** `module.security_baseline.aws_iam_policy_document.key`

**Arquivo:** `/modules/security-baseline/kms.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 6. Checkov — CKV_AWS_111

**Recurso:** `aws_iam_policy_document.state_kms`

**Arquivo:** `/bootstrap/main.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 7. Checkov — CKV_AWS_111

**Recurso:** `module.security_baseline.aws_iam_policy_document.key`

**Arquivo:** `/modules/security-baseline/kms.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 8. Checkov — CKV_AWS_356

**Recurso:** `aws_iam_policy_document.state_kms`

**Arquivo:** `/bootstrap/main.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 9. Checkov — CKV_AWS_356

**Recurso:** `module.security_baseline.aws_iam_policy_document.key`

**Arquivo:** `/modules/security-baseline/kms.tf`

**Classificação preliminar:** REVISÃO DE CONTEXTO

**Justificativa:** Política KMS com delegação IAM; analisar principal, ações, condições e escopo efetivo da chave.

**Limitação:** Não classificar automaticamente como falso positivo.

**Validação:** PENDENTE

### 10. Checkov — CKV_AWS_65

**Recurso:** `module.workload.aws_ecs_cluster.this`

**Arquivo:** `/modules/workload/cluster.tf`

**Classificação preliminar:** POSSÍVEL LIMITAÇÃO ESTÁTICA

**Justificativa:** Container Insights está declarado como habilitado no perfil S3.

**Limitação:** Verificar valor resolvido; declaração isolada não prova operação.

**Validação:** PENDENTE

### 11. Trivy — AWS-0053

**Recurso:** `module.edge`

**Arquivo:** `../modules/edge/alb.tf`

**Classificação preliminar:** RISCO ARQUITETURAL RESIDUAL

**Justificativa:** ALB público é necessário ao desenho de exposição da aplicação.

**Limitação:** WAF mitiga parte do risco, mas não elimina a exposição.

**Validação:** PENDENTE

### 12. Trivy — AWS-0089

**Recurso:** `module.edge`

**Arquivo:** `../modules/edge/alb.tf`

**Classificação preliminar:** LACUNA DE LOGGING

**Justificativa:** Bucket sem registro de acesso ao próprio bucket.

**Limitação:** Avaliar necessidade, cobertura alternativa e viabilidade.

**Validação:** PENDENTE

### 13. Trivy — AWS-0089

**Recurso:** `module.security_baseline`

**Arquivo:** `../modules/security-baseline/audit_bucket.tf`

**Classificação preliminar:** LACUNA DE LOGGING

**Justificativa:** Bucket sem registro de acesso ao próprio bucket.

**Limitação:** Avaliar necessidade, cobertura alternativa e viabilidade.

**Validação:** PENDENTE

### 14. Trivy — AWS-0132

**Recurso:** `module.edge`

**Arquivo:** `../modules/edge/alb.tf`

**Classificação preliminar:** RESTRIÇÃO ARQUITETURAL A VALIDAR

**Justificativa:** Bucket de logs do ALB usa SSE-S3, não CMK.

**Limitação:** Verificar compatibilidade do serviço e documentar risco residual.

**Validação:** PENDENTE

### 15. Trivy — AWS-0163

**Recurso:** `module.security_baseline`

**Arquivo:** `../modules/security-baseline/audit_bucket.tf`

**Classificação preliminar:** LACUNA DE LOGGING

**Justificativa:** Bucket associado ao CloudTrail sem bucket access logging.

**Limitação:** Correlacionar com AWS-0089 para evitar dupla contagem conceitual.

**Validação:** PENDENTE

## Limitações metodológicas

1. Os recursos não foram implantados em ambiente AWS.
2. Os testes Terraform utilizaram providers simulados.
3. A análise estática pode não resolver determinadas expressões.
4. Um mesmo problema pode gerar ocorrências em regras distintas.
5. A quantidade de alertas não equivale ao nível de conformidade PCI DSS.
6. A classificação normativa requer verificação independente.
