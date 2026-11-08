# Revisão semântica preliminar dos 18 itens restantes

Análise declarativa, sem implantação AWS.
As classificações não constituem conformidade PCI DSS.

## Item 01 — Serviços/portas aprovados; entrada restrita

**Requisito:** 1.2.5 / 1.3.1 / 1.4.2

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Regras de entrada HTTPS e restrições por security groups.

**Limitação:** Aprovação formal dos serviços e fluxos não demonstrada.

**Validação normativa:** PENDENTE

## Item 02 — Saída restrita

**Requisito:** 1.3.2

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Restrições de rede declaradas em security groups e rotas.

**Limitação:** Não demonstra revisão completa de todas as saídas.

**Validação normativa:** PENDENTE

## Item 03 — Segmentação entre redes confiáveis e não confiáveis

**Requisito:** 1.4.1

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Separação de sub-redes públicas, aplicação e dados.

**Limitação:** Efetividade da segmentação não testada operacionalmente.

**Validação normativa:** PENDENTE

## Item 04 — Revisão semestral de regras

**Requisito:** 1.2.7

**Classificação:** NAO_DEMONSTRADO

**Evidência:** Infraestrutura versionada em Terraform.

**Limitação:** Revisão semestral formal das regras não comprovada.

**Validação normativa:** PENDENTE

## Item 05 — Padrões de configuração, só serviços necessários

**Requisito:** 2.2.1 / 2.2.5

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Configurações de segurança padronizadas em módulos Terraform.

**Limitação:** Não comprova todos os padrões e procedimentos organizacionais.

**Validação normativa:** PENDENTE

## Item 06 — Acesso administrativo não-console cifrado

**Requisito:** 2.2.7

**Classificação:** NAO_DEMONSTRADO

**Evidência:** Controles de rede e acesso relacionados.

**Limitação:** Administração não console com criptografia forte não comprovada.

**Validação normativa:** PENDENTE

## Item 07 — SAD/dados sensíveis não armazenados

**Requisito:** 3.3

**Classificação:** NAO_DEMONSTRADO

**Evidência:** Configurações relacionadas à proteção de dados.

**Limitação:** Ausência de armazenamento de dados sensíveis de autenticação não comprovada.

**Validação normativa:** PENDENTE

## Item 09 — Gestão de chaves

**Requisito:** 3.6 / 3.7

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Recursos AWS KMS e referências a chaves de criptografia.

**Limitação:** Ciclo completo de gerenciamento de chaves não comprovado.

**Validação normativa:** PENDENTE

## Item 12 — Identificar vulnerabilidades / inventário

**Requisito:** 6.3.1 / 6.3.2

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** AWS Inspector e varredura aprimorada de imagens ECR.

**Limitação:** Inventário completo de vulnerabilidades e correções não comprovado.

**Validação normativa:** PENDENTE

## Item 13 — Proteção automatizada de aplicações web públicas

**Requisito:** 6.4.2

**Classificação:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidência:** Mecanismos de proteção de aplicação web com AWS WAF.

**Limitação:** Efetividade e operação do WAF não verificadas.

**Validação normativa:** PENDENTE

## Item 14 — Controle de mudanças

**Requisito:** 6.5.1

**Classificação:** NAO_DEMONSTRADO

**Evidência:** Arquivos Terraform versionáveis.

**Limitação:** Processo formal de aprovação e controle de mudanças não comprovado.

**Validação normativa:** PENDENTE

## Item 15 — Menor privilégio

**Requisito:** 7.2.x

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Políticas e papéis IAM declarados.

**Limitação:** Menor privilégio efetivo requer análise completa das permissões.

**Validação normativa:** PENDENTE

## Item 16 — Política de senhas e autenticação

**Requisito:** 8.3.6 / 8.3.9

**Classificação:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidência:** Política IAM de senhas com comprimento e demais restrições.

**Limitação:** Aplicabilidade a todos os métodos de autenticação não demonstrada.

**Validação normativa:** PENDENTE

## Item 18 — Credenciais de contas de aplicação e sistema com login interativo

**Requisito:** 8.6.2

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Mecanismos relacionados a autenticação e credenciais.

**Limitação:** Gestão de contas de aplicação e sistema não comprovada integralmente.

**Validação normativa:** PENDENTE

## Item 20 — Proteção e integridade dos logs

**Requisito:** 10.3.2 / 10.3.4

**Classificação:** EVIDENCIA_DECLARATIVA_IDENTIFICADA

**Evidência:** CloudTrail com validação de integridade dos arquivos de log.

**Limitação:** Verificação operacional da integridade não realizada.

**Validação normativa:** PENDENTE

## Item 23 — Falhas de controles críticos detectadas

**Requisito:** 10.7.2

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** Alarmes para alterações e falhas em controles de segurança.

**Limitação:** Detecção e resposta efetivas não verificadas.

**Validação normativa:** PENDENTE

## Item 25 — Detecção de intrusão

**Requisito:** 11.5.1

**Classificação:** EVIDENCIA_PARCIAL

**Evidência:** AWS GuardDuty com funcionalidades de detecção declaradas.

**Limitação:** Cobertura operacional de detecção de intrusão não comprovada.

**Validação normativa:** PENDENTE

## Item 28 — Provedores multi-tenant

**Requisito:** A1

**Classificação:** NAO_DEMONSTRADO

**Evidência:** Arquitetura e documentação técnica disponíveis.

**Limitação:** Requisitos adicionais de provedores multitenant não demonstrados.

**Validação normativa:** PENDENTE
