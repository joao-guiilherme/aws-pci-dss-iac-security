# Revisão semântica preliminar dos controles críticos

Esta revisão avalia evidências declarativas do Terraform.
Não constitui atestado de conformidade PCI DSS.

## Item 08 — Proteção do PAN em repouso

**Requisito mapeado:** 3.5.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/data/rds.tf; modules/data/redis.tf`

**Evidência:** RDS e Redis possuem criptografia em repouso declarada.

**Limitação:** Não demonstra identificação, armazenamento ou proteção específica do PAN.

## Item 10 — Criptografia em trânsito

**Requisito mapeado:** 4.2.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/edge/alb.tf; modules/data/rds.tf; modules/data/redis.tf`

**Evidência:** HTTPS nos listeners, TLS configurável no RDS e criptografia em trânsito no Redis.

**Limitação:** Não comprova criptografia em todos os caminhos; ALB para aplicação utiliza HTTP.

## Item 11 — Proteção contra malware

**Requisito mapeado:** 5.x

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/security-baseline/detection.tf`

**Evidência:** GuardDuty e recursos de detecção de ameaças declarados.

**Limitação:** Não comprova proteção antimalware completa nem sua eficácia operacional.

## Item 17 — Autenticação multifator

**Requisito mapeado:** 8.4.x

**Classificação:** NAO_DEMONSTRADO

**Arquivos:** `modules/security-baseline/account.tf; modules/security-baseline/alerting.tf`

**Evidência:** Existe filtro para detectar login de usuário IAM sem MFA.

**Limitação:** Detecção de login sem MFA não equivale à obrigatoriedade de MFA.

## Item 19 — Logs de auditoria

**Requisito mapeado:** 10.2.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/security-baseline/cloudtrail.tf; modules/network/main.tf`

**Evidência:** CloudTrail multirregional, validação de logs e VPC Flow Logs condicionais.

**Limitação:** Não demonstra cobertura completa dos eventos exigidos nem geração operacional.

## Item 21 — Revisão automatizada de logs

**Requisito mapeado:** 10.4.1.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/security-baseline/alerting.tf`

**Evidência:** Filtros CloudWatch, alarmes, EventBridge e SNS.

**Limitação:** Alertas não comprovam revisão completa, investigação e resposta.

## Item 22 — Retenção e disponibilidade dos logs

**Requisito mapeado:** 10.5.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/security-baseline/audit_bucket.tf; modules/security-baseline/alerting.tf`

**Evidência:** Há mecanismos declarados de retenção e armazenamento de logs.

**Limitação:** Não comprova disponibilidade imediata dos últimos três meses nem retenção efetiva.

## Item 24 — Varreduras internas de vulnerabilidade

**Requisito mapeado:** 11.3.1

**Classificação:** EVIDENCIA_PARCIAL

**Arquivos:** `modules/security-baseline/detection.tf`

**Evidência:** AWS Inspector e varredura aprimorada do ECR.

**Limitação:** Não substituem necessariamente varreduras internas de todos os componentes.

## Item 26 — Integridade de arquivos críticos

**Requisito mapeado:** 11.5.2

**Classificação:** NAO_DEMONSTRADO

**Arquivos:** `modules/security-baseline/config.tf`

**Evidência:** AWS Config oferece mecanismos de avaliação de configurações.

**Limitação:** Não foi demonstrado mecanismo específico de monitoramento de integridade de arquivos.

## Item 27 — Controles organizacionais

**Requisito mapeado:** 12.x

**Classificação:** NAO_DEMONSTRADO

**Arquivos:** `docs/LIMITATIONS.md`

**Evidência:** Documentação reconhece limitações do escopo técnico.

**Limitação:** Políticas, treinamento, resposta a incidentes e governança dependem de processos externos.
