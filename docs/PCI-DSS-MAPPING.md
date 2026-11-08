# Mapeamento indicativo: controle de IaC -> PCI DSS v4.0.1

> Mapeamento do autor, **a validar contra o texto oficial do PCI DSS v4.0.1**. Cobertura:
> **T** = tecnicamente implementável/verificável por IaC; **P** = parcial (depende de processo/pessoas);
> **N** = fora do alcance da IaC.
> Verificação: **TF** `terraform test` · **CK** Checkov/Trivy · **OPA** Conftest · **CFG** AWS Config · **SH** Security Hub PCI v4.0.1 · **GD** GuardDuty.

| Req. | Tema | Implementação no código | Verificação | Cob. |
|---|---|---|---|---|
| 1.2.5 / 1.3.1 / 1.4.2 | Serviços/portas aprovados; entrada restrita | SGs por referência; ALB público só 443; ALB interno só `admin_cidrs`; default SG vazio (`network`, `edge`, `workload`) | TF, CK, OPA, CFG (`VPC_DEFAULT_SECURITY_GROUP_CLOSED`, `INCOMING_SSH_DISABLED`, `RDS_INSTANCE_PUBLIC_ACCESS_CHECK`) | T |
| 1.3.2 | Saída restrita | Egress por SG limitado a 5432/6379/443; `egress_allowed_cidrs` | TF, OPA | P (sem allowlist por FQDN) |
| 1.4.1 | Segmentação confiável x não confiável | 3 camadas, dados sem rota default, NACL de dados | TF | T |
| 1.2.7 | Revisão semestral de regras | Histórico Git/PR e `plan` como trilha | - | P |
| 2.2.1 / 2.2.5 | Padrões de configuração, só serviços necessários | Módulos versionados, containers com `readonlyRootFilesystem` e sem capabilities | CK | P |
| 2.2.7 | Acesso administrativo não-console cifrado | Sem SSH; `enable_execute_command=false` | CK | T |
| 3.3 | SAD/dados sensíveis não armazenados | WAF redige `authorization`/`cookie`; `pgaudit.log_parameter` desligado | revisão | P |
| 3.5.1 | PAN ilegível em repouso | RDS/Redis/ECR/S3/logs/EBS com KMS (CMK em S2/S3) | TF, CK, OPA, CFG (`RDS_STORAGE_ENCRYPTED`, ...), SH | T (criptografia de campo da app: N) |
| 3.6 / 3.7 | Gestão de chaves | CMKs por finalidade, rotação anual, janela de deleção 30 d; segredos de app como containers vazios | CK, OPA, CFG (`CMK_BACKING_KEY_ROTATION_ENABLED`) | P (custódia dividida, cerimônia de chaves: N) |
| 4.2.1 | Criptografia forte em trânsito | TLS 1.2+/1.3 no ALB; `rds.force_ssl`; Redis TLS+AUTH; `sslmode=require` | TF, OPA, CK, CFG (`ELB_TLS_HTTPS_LISTENERS_ONLY`) | P (ALB->task em HTTP) |
| 5.x | Anti-malware | GuardDuty Malware Protection (EBS) + Runtime Monitoring ECS | GD | P |
| 6.3.1 / 6.3.2 | Identificar vulnerabilidades / inventário | ECR imutável, scan on push + Inspector contínuo | TF, OPA, CFG (`ECR_PRIVATE_IMAGE_SCANNING_ENABLED`) | P |
| 6.4.2 | Solução automatizada p/ apps web públicas | WAFv2 (Common, KnownBadInputs, SQLi, IpReputation, rate limit) + logs | TF, CFG (`ALB_WAF_ENABLED`) | T |
| 6.5.1 | Controle de mudanças | Git + PR + `plan` + CI + `terraform test` | CI | P |
| 7.2.x | Menor privilégio | Roles de execução/tarefa por serviço, segredos por serviço, sem `*:*`, Access Analyzer | CK, OPA, CFG (`IAM_POLICY_NO_STATEMENTS_WITH_ADMIN_ACCESS`) | P (IAM humano e DB: N) |
| 8.3.6 / 8.3.9 | Senhas >= 12 e rotação | `aws_iam_account_password_policy` (14 / 90 d) | CFG (`IAM_PASSWORD_POLICY`) | T (IAM) |
| 8.4.x | MFA | Alarme `console-no-mfa`; Config MFA | CFG, alarmes | P |
| 8.6.2 | Sem senhas em código | RDS managed password; Secrets Manager; `gitleaks` | gitleaks, TF | T |
| 10.2.1 | Logs de auditoria | CloudTrail multi-região, Flow Logs, ALB/WAF logs, RDS (pgaudit) | TF, CFG (`CLOUD_TRAIL_ENABLED`, `VPC_FLOW_LOGS_ENABLED`) | T |
| 10.3.2 / 10.3.4 | Proteção e integridade dos logs | S3 versionado, SSL-only, KMS, validação de arquivos, Object Lock opcional | CFG (`CLOUD_TRAIL_LOG_FILE_VALIDATION_ENABLED`) | T |
| 10.4.1.1 | Revisão automatizada de logs | Metric filters + alarmes + EventBridge -> SNS | alarmes | P (alguém precisa responder) |
| 10.5.1 | Retenção 12 meses (3 online) | 400 dias no CloudWatch e S3 (Glacier após 90 d) | TF, OPA (warn), CFG (`CW_LOGGROUP_RETENTION_PERIOD_CHECK`) | T |
| 10.7.x | Falhas de controles críticos detectadas | Config + Security Hub + EventBridge | SH | P |
| 11.3.1 | Varreduras internas de vulnerabilidade | Inspector (imagens) | SH | P (ASV externo 11.3.2: N) |
| 11.5.1 | Detecção de intrusão | GuardDuty (S3, RDS login, Runtime) | GD | P |
| 11.5.2 | Detecção de mudanças | AWS Config (recorder) | CFG | P |
| 12.x | Políticas, risco, IR, treinamento | - | - | N |
| A1 | Provedores multi-tenant | - | - | N |
