# Análise crítica de lacunas e limitações PCI DSS

## Escopo

Este relatório apresenta uma avaliação preliminar de dez itens prioritários da matriz de rastreabilidade. Não constitui avaliação formal de conformidade PCI DSS.

## Item 08 — 3.5.1

**Tema:** Proteção de dados armazenados

**Arquivos candidatos:** modules/data/rds.tf; modules/data/redis.tf

**Análise preliminar:** A criptografia de armazenamento não demonstra isoladamente que o PAN está protegido conforme todas as condições aplicáveis.

**Limitação:** Exige avaliação da arquitetura de dados e dos mecanismos efetivamente utilizados para proteção do PAN.

**Situação:** pendente de validação técnica e normativa.

## Item 10 — 4.2.1

**Tema:** Criptografia em trânsito

**Arquivos candidatos:** modules/edge/alb.tf; modules/data/rds.tf; modules/data/redis.tf

**Análise preliminar:** A configuração ALB para ECS utiliza HTTP.

**Limitação:** É necessário delimitar o escopo das comunicações, a aplicabilidade normativa e as garantias operacionais.

**Situação:** pendente de validação técnica e normativa.

## Item 11 — 5.x

**Tema:** Proteção contra malware

**Arquivos candidatos:** modules/security-baseline/detection.tf

**Análise preliminar:** A existência de mecanismos de detecção não comprova proteção integral contra malware.

**Limitação:** Exige avaliação de cobertura, políticas e operação.

**Situação:** pendente de validação técnica e normativa.

## Item 17 — 8.4.x

**Tema:** Autenticação multifator

**Arquivos candidatos:** modules/security-baseline/account.tf; modules/security-baseline/alerting.tf

**Análise preliminar:** Monitoramento relacionado a MFA não comprova imposição.

**Limitação:** Exige evidências de autenticação e políticas de acesso.

**Situação:** pendente de validação técnica e normativa.

## Item 19 — 10.2.1

**Tema:** Auditoria

**Arquivos candidatos:** modules/security-baseline/cloudtrail.tf; modules/network/main.tf

**Análise preliminar:** A existência de CloudTrail não demonstra cobertura de todos os eventos exigidos.

**Limitação:** Exige análise de seletores, fontes e geração efetiva.

**Situação:** pendente de validação técnica e normativa.

## Item 21 — 10.4.1.1

**Tema:** Revisão automatizada de logs

**Arquivos candidatos:** modules/security-baseline/alerting.tf

**Análise preliminar:** Alarmes isolados não comprovam o processo completo de revisão e tratamento.

**Limitação:** Exige análise do mecanismo de revisão e resposta.

**Situação:** pendente de validação técnica e normativa.

## Item 22 — 10.5.1

**Tema:** Retenção e disponibilidade de logs

**Arquivos candidatos:** modules/security-baseline/audit_bucket.tf; modules/security-baseline/alerting.tf

**Análise preliminar:** Retenção declarada não comprova disponibilidade dos registros durante o período exigido.

**Limitação:** Exige validação operacional da retenção e recuperação.

**Situação:** pendente de validação técnica e normativa.

## Item 24 — 11.3.1

**Tema:** Varreduras internas

**Arquivos candidatos:** modules/security-baseline/detection.tf

**Análise preliminar:** Serviços de detecção e avaliação de vulnerabilidades não comprovam cobertura integral das varreduras exigidas.

**Limitação:** Exige evidências de escopo, frequência e tratamento.

**Situação:** pendente de validação técnica e normativa.

## Item 26 — 11.5.2

**Tema:** Integridade de arquivos

**Arquivos candidatos:** modules/security-baseline/config.tf

**Análise preliminar:** Não foi demonstrado mecanismo específico de monitoramento de integridade de arquivos críticos.

**Limitação:** Controle não demonstrado no escopo avaliado.

**Situação:** pendente de validação técnica e normativa.

## Item 27 — 12.x

**Tema:** Governança e processos

**Arquivos candidatos:** docs/LIMITATIONS.md

**Análise preliminar:** A configuração de infraestrutura não comprova políticas, treinamento e processos organizacionais.

**Limitação:** Depende de documentação e evidências externas ao Terraform.

**Situação:** pendente de validação técnica e normativa.

## Considerações metodológicas

A análise foi conduzida sem provisionamento de recursos em ambiente AWS. Os resultados se limitam à inspeção das configurações, aos testes com providers simulados e às verificações estáticas realizadas.

A ausência de um alerta não demonstra, isoladamente, o atendimento de um requisito PCI DSS.

As conclusões normativas dependem de confronto com os requisitos e procedimentos de teste oficiais da versão aplicável do PCI DSS.
