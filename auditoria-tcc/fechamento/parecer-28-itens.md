# Revisao documental dos 28 itens PCI DSS

## Natureza da avaliacao

A matriz apresenta classificacoes tecnicas preliminares fundamentadas nas evidencias documentadas no projeto.

Nao constitui avaliacao formal de conformidade PCI DSS.
A correspondencia normativa e os procedimentos de teste oficiais exigem verificacao especifica.

## Item 01 - 1.2.5 / 1.3.1 / 1.4.2

**Tema:** Serviços/portas aprovados; entrada restrita

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Regras de entrada HTTPS e restrições por security groups.

**Limitacoes:**

Aprovação formal dos serviços e fluxos não demonstrada.

**Referencias:**

modules/network/main.tf; modules/edge/alb.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 02 - 1.3.2

**Tema:** Saída restrita

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Restrições de rede declaradas em security groups e rotas.

**Limitacoes:**

Não demonstra revisão completa de todas as saídas.

**Referencias:**

modules/network/main.tf; modules/workload/services.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 03 - 1.4.1

**Tema:** Segmentação entre redes confiáveis e não confiáveis

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Separação de sub-redes públicas, aplicação e dados.

**Limitacoes:**

Efetividade da segmentação não testada operacionalmente.

**Referencias:**

modules/network/main.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 04 - 1.2.7

**Tema:** Revisão semestral de regras

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Infraestrutura versionada em Terraform.

**Limitacoes:**

Revisão semestral formal das regras não comprovada.

**Referencias:**

docs/EXPERIMENT-PROTOCOL.md

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 05 - 2.2.1 / 2.2.5

**Tema:** Padrões de configuração, só serviços necessários

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Configurações de segurança padronizadas em módulos Terraform.

**Limitacoes:**

Não comprova todos os padrões e procedimentos organizacionais.

**Referencias:**

modules/workload/services.tf; modules/security-baseline/account.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 06 - 2.2.7

**Tema:** Acesso administrativo não-console cifrado

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Controles de rede e acesso relacionados.

**Limitacoes:**

Administração não console com criptografia forte não comprovada.

**Referencias:**

modules/edge/alb.tf; modules/workload/services.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 07 - 3.3

**Tema:** SAD/dados sensíveis não armazenados

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Configurações relacionadas à proteção de dados.

**Limitacoes:**

Ausência de armazenamento de dados sensíveis de autenticação não comprovada.

**Referencias:**

modules/edge/waf.tf; modules/data/rds.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 08 - 3.5.1

**Tema:** PAN ilegível em repouso

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

RDS e Redis possuem criptografia em repouso declarada.

**Limitacoes:**

Não demonstra identificação, armazenamento ou proteção específica do PAN.

**Referencias:**

modules/data/rds.tf; modules/data/redis.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 09 - 3.6 / 3.7

**Tema:** Gestão de chaves

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Recursos AWS KMS e referências a chaves de criptografia.

**Limitacoes:**

Ciclo completo de gerenciamento de chaves não comprovado.

**Referencias:**

modules/security-baseline/kms.tf; modules/data/secrets.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 10 - 4.2.1

**Tema:** Criptografia forte em trânsito

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

HTTPS nos listeners, TLS configurável no RDS e criptografia em trânsito no Redis.

**Limitacoes:**

Não comprova criptografia em todos os caminhos; ALB para aplicação utiliza HTTP.

**Referencias:**

modules/edge/alb.tf; modules/data/rds.tf; modules/data/redis.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 11 - 5.x

**Tema:** Proteção contra malware

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

GuardDuty e recursos de detecção de ameaças declarados.

**Limitacoes:**

Não comprova proteção antimalware completa nem sua eficácia operacional.

**Referencias:**

modules/security-baseline/detection.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 12 - 6.3.1 / 6.3.2

**Tema:** Identificar vulnerabilidades / inventário

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

AWS Inspector e varredura aprimorada de imagens ECR.

**Limitacoes:**

Inventário completo de vulnerabilidades e correções não comprovado.

**Referencias:**

modules/workload/ecr.tf; modules/security-baseline/detection.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 13 - 6.4.2

**Tema:** Proteção automatizada de aplicações web públicas

**Classificacao preliminar:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidencia documentada:**

Mecanismos de proteção de aplicação web com AWS WAF.

**Limitacoes:**

Efetividade e operação do WAF não verificadas.

**Referencias:**

modules/edge/waf.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 14 - 6.5.1

**Tema:** Controle de mudanças

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Arquivos Terraform versionáveis.

**Limitacoes:**

Processo formal de aprovação e controle de mudanças não comprovado.

**Referencias:**

docs/EXPERIMENT-PROTOCOL.md

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 15 - 7.2.x

**Tema:** Menor privilégio

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Políticas e papéis IAM declarados.

**Limitacoes:**

Menor privilégio efetivo requer análise completa das permissões.

**Referencias:**

modules/workload/iam.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 16 - 8.3.6 / 8.3.9

**Tema:** Política de senhas e autenticação

**Classificacao preliminar:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidencia documentada:**

Política IAM de senhas com comprimento e demais restrições.

**Limitacoes:**

Aplicabilidade a todos os métodos de autenticação não demonstrada.

**Referencias:**

modules/security-baseline/account.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 17 - 8.4.x

**Tema:** MFA

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Existe filtro para detectar login de usuário IAM sem MFA.

**Limitacoes:**

Detecção de login sem MFA não equivale à obrigatoriedade de MFA.

**Referencias:**

modules/security-baseline/account.tf; modules/security-baseline/alerting.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 18 - 8.6.2

**Tema:** Credenciais de contas de aplicação e sistema com login interativo

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Mecanismos relacionados a autenticação e credenciais.

**Limitacoes:**

Gestão de contas de aplicação e sistema não comprovada integralmente.

**Referencias:**

modules/data/secrets.tf; modules/data/rds.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 19 - 10.2.1

**Tema:** Logs de auditoria

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

CloudTrail multirregional, validação de logs e VPC Flow Logs condicionais.

**Limitacoes:**

Não demonstra cobertura completa dos eventos exigidos nem geração operacional.

**Referencias:**

modules/security-baseline/cloudtrail.tf; modules/network/main.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 20 - 10.3.2 / 10.3.4

**Tema:** Proteção e integridade dos logs

**Classificacao preliminar:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidencia documentada:**

CloudTrail com validação de integridade dos arquivos de log.

**Limitacoes:**

Verificação operacional da integridade não realizada.

**Referencias:**

modules/security-baseline/audit_bucket.tf; modules/security-baseline/cloudtrail.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 21 - 10.4.1.1

**Tema:** Revisão automatizada de logs

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Filtros CloudWatch, alarmes, EventBridge e SNS.

**Limitacoes:**

Alertas não comprovam revisão completa, investigação e resposta.

**Referencias:**

modules/security-baseline/alerting.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 22 - 10.5.1

**Tema:** Retenção de logs por 12 meses e disponibilidade dos últimos 3 meses

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Há mecanismos declarados de retenção e armazenamento de logs.

**Limitacoes:**

Não comprova disponibilidade imediata dos últimos três meses nem retenção efetiva.

**Referencias:**

modules/security-baseline/audit_bucket.tf; modules/security-baseline/alerting.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 23 - 10.7.2

**Tema:** Falhas de controles críticos detectadas

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

Alarmes para alterações e falhas em controles de segurança.

**Limitacoes:**

Detecção e resposta efetivas não verificadas.

**Referencias:**

modules/security-baseline/config.tf; modules/security-baseline/alerting.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 24 - 11.3.1

**Tema:** Varreduras internas de vulnerabilidade

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

AWS Inspector e varredura aprimorada do ECR.

**Limitacoes:**

Não substituem necessariamente varreduras internas de todos os componentes.

**Referencias:**

modules/security-baseline/detection.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 25 - 11.5.1

**Tema:** Detecção de intrusão

**Classificacao preliminar:** EVIDENCIA_PARCIAL

**Evidencia documentada:**

AWS GuardDuty com funcionalidades de detecção declaradas.

**Limitacoes:**

Cobertura operacional de detecção de intrusão não comprovada.

**Referencias:**

modules/security-baseline/detection.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 26 - 11.5.2

**Tema:** Detecção de mudanças em arquivos críticos

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

AWS Config oferece mecanismos de avaliação de configurações.

**Limitacoes:**

Não foi demonstrado mecanismo específico de monitoramento de integridade de arquivos.

**Referencias:**

modules/security-baseline/config.tf

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 27 - 12.x

**Tema:** Políticas, risco, IR, treinamento

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Documentação reconhece limitações do escopo técnico.

**Limitacoes:**

Políticas, treinamento, resposta a incidentes e governança dependem de processos externos.

**Referencias:**

docs/LIMITATIONS.md

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---

## Item 28 - A1

**Tema:** Provedores multi-tenant

**Classificacao preliminar:** NAO_DEMONSTRADO

**Evidencia documentada:**

Arquitetura e documentação técnica disponíveis.

**Limitacoes:**

Requisitos adicionais de provedores multitenant não demonstrados.

**Referencias:**

docs/LIMITATIONS.md

**Conclusao:** conformidade nao demonstrada no escopo deste estudo.

---
