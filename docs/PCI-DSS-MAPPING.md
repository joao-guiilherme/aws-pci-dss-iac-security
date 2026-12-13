# Mapeamento: controle de IaC -> PCI DSS v4.0.1

> Classificação final usada no TCC, segundo os critérios do Quadro 3 do trabalho. A matriz completa, com referências de código por item, está em [`auditoria-tcc/fechamento/matriz-28-itens-fechamento.csv`](../auditoria-tcc/fechamento/matriz-28-itens-fechamento.csv).
>
> Cobertura (classificação da evidência técnica, não do grau de conformidade):
> **I** = evidência declarativa identificada: recurso declarado, habilitado no S3, aprovado por verificação automatizada e sem depender de componente não declarado;
> **P** = evidência parcial: recurso declarado e habilitado, mas a comprovação depende de operação, dados reais ou componentes não declarados;
> **N** = não demonstrado: sem recurso que implemente o requisito, ou requisito dependente de processo, revisão periódica, pessoas ou do provedor.
> Verificação: **TF** `terraform test` · **CK** Checkov/Trivy · **OPA** Conftest · **CFG** AWS Config · **SH** Security Hub PCI v4.0.1 · **GD** GuardDuty.

| Req. | Tema | Implementação no código | Verificação | Cob. |
|---|---|---|---|---|
| 1.2.5 / 1.3.1 / 1.4.2 | Serviços/portas aprovados; entrada restrita | SGs por referência; ALB público só 443; ALB interno só `admin_cidrs`; default SG vazio (`network`, `edge`, `workload`) | TF, CK, OPA, CFG (`VPC_DEFAULT_SECURITY_GROUP_CLOSED`, `INCOMING_SSH_DISABLED`, `RDS_INSTANCE_PUBLIC_ACCESS_CHECK`) | P (regras declaradas; aprovações e escopo do CDE não demonstrados) |
| 1.3.2 | Saída restrita | Egress por SG limitado a 5432/6379/443; `egress_allowed_cidrs` | TF, OPA | P (sem allowlist por FQDN) |
| 1.4.1 | Segmentação entre redes confiáveis e não confiáveis | Subnets públicas, de aplicação e de dados; tabela de rotas de dados sem rota padrão; NACL opcional | TF, CK | P (configuração declarada; isolamento efetivo não testado) |
| 1.2.7 | Revisão semestral de regras | Histórico Git/PR e `plan` como trilha | - | N (revisão semestral formal das regras não comprovada) |
| 2.2.1 / 2.2.5 | Padrões de configuração, só serviços necessários | Módulos versionados, containers com `readonlyRootFilesystem` e sem capabilities | CK | P |
| 2.2.7 | Acesso administrativo não-console cifrado | Ausência de SSH e ECS Exec desabilitado; outros caminhos administrativos não avaliados | TF, CK | N (administração não console com criptografia forte não comprovada) |
| 3.3 | SAD/dados sensíveis não armazenados | WAF redige `authorization`/`cookie`; `pgaudit.log_parameter` desligado | revisão | N (ausência de armazenamento de dados sensíveis de autenticação não comprovada) |
| 3.5.1 | PAN ilegível em repouso | RDS e Redis com criptografia em repouso; CMK em S2/S3. Não há demonstração de proteção do PAN em nível de aplicação ou de outro mecanismo complementar exigível | TF, CK, OPA | P (criptografia de armazenamento não demonstra, isoladamente, que o PAN está ilegível conforme o requisito) |
| 3.6 / 3.7 | Gestão de chaves | CMKs por finalidade, rotação anual, janela de deleção 30 d; segredos de app como containers vazios | CK, OPA, CFG (`CMK_BACKING_KEY_ROTATION_ENABLED`) | P (custódia dividida, cerimônia de chaves: N) |
| 4.2.1 | Criptografia forte em trânsito | S1: política TLS legada no ALB e TLS não exigido no RDS; S2/S3: TLS moderno no ALB e rds.force_ssl; Redis com TLS | TF, CK, OPA | P (ALB para ECS em HTTP; sem validação operacional) |
| 5.x | Proteção contra malware | GuardDuty desabilitado em S1 e habilitado em S2/S3; funcionalidades específicas de proteção dependem dos recursos configurados nos módulos | TF, revisão do código | P (proteção efetiva contra malware não avaliada) |
| 6.3.1 / 6.3.2 | Identificar vulnerabilidades / inventário | ECR imutável, scan on push + Inspector contínuo | TF, OPA, CFG (`ECR_PRIVATE_IMAGE_SCANNING_ENABLED`) | P |
| 6.4.2 | Proteção automatizada de aplicações web públicas | WAFv2 com regras gerenciadas, rate limit e logs; desabilitado em S1 e habilitado em S2/S3 | TF, CK | I (eficácia e operação do WAF não testadas) |
| 6.5.1 | Controle de mudanças | Git + PR + `plan` + CI + `terraform test` | CI | N (processo formal de aprovação de mudanças não comprovado) |
| 7.2.x | Menor privilégio | Roles de execução/tarefa por serviço, segredos por serviço, sem `*:*`, Access Analyzer | CK, OPA, CFG (`IAM_POLICY_NO_STATEMENTS_WITH_ADMIN_ACCESS`) | P (IAM humano e DB: N) |
| 8.3.6 / 8.3.9 | Política de senhas e autenticação | Hardening de conta desabilitado em S1 e habilitado em S2/S3; política IAM declarada com mínimo de 14 caracteres e expiração em 90 dias | TF, CK | I (escopo limitado ao IAM; autenticação efetiva não avaliada) |
| 8.4.x | MFA | Alarme `console-no-mfa`; Config MFA | CFG, alarmes | N (detecção de login sem MFA não equivale à obrigatoriedade de MFA) |
| 8.6.2 | Credenciais de contas de aplicação e sistema com login interativo | RDS com senha gerenciada, Secrets Manager e Gitleaks. Não foi demonstrado o inventário das contas com login interativo nem a ausência de credenciais embutidas em todos os componentes | TF, Gitleaks | P (ausência de credenciais hardcoded não comprovada em todo o escopo) |
| 10.2.1 | Logs de auditoria | S1: CloudTrail, Flow Logs, logs ALB e auditoria RDS desabilitados; S2: CloudTrail, Flow Logs e logs ALB habilitados, sem auditoria RDS; S3: todos esses mecanismos habilitados | TF, CK | P (geração e cobertura efetiva dos eventos não verificadas) |
| 10.3.2 / 10.3.4 | Proteção e integridade dos logs | Configurações de S3, criptografia, políticas de transporte seguro e validação de arquivos do CloudTrail | TF, CK | I (integridade e proteção operacional não testadas) |
| 10.4.1.1 | Revisão automatizada de logs | Metric filters + alarmes + EventBridge -> SNS | alarmes | P (alguém precisa responder) |
| 10.5.1 | Retenção de logs por 12 meses e disponibilidade dos últimos 3 meses | CloudWatch configurado para 30 dias no S1, 90 dias no S2 e 400 dias no S3; políticas de ciclo de vida S3 variam conforme o recurso | TF, CK, OPA | P (S1/S2 têm retenção CloudWatch inferior a 12 meses; S3 não possui validação operacional de retenção e disponibilidade) |
| 10.7.2 | Falhas de controles críticos detectadas | Config + Security Hub + EventBridge | SH | P |
| 11.3.1 | Varreduras internas de vulnerabilidade | Amazon Inspector habilitado no S3 para cobertura compatível com os tipos de recurso suportados | TF, CK | P (não substitui varredura interna completa do ambiente) |
| 11.5.1 | Detecção de intrusão | GuardDuty (S3, RDS login, Runtime) | GD | P |
| 11.5.2 | Detecção de mudanças em arquivos críticos | AWS Config registra alterações de configuração de recursos suportados, mas não demonstra monitoramento de integridade de arquivos críticos com comparação pelo menos semanal | Revisão do código | N (controle específico de integridade de arquivos não implementado no escopo avaliado) |
| 12.x | Políticas, risco, IR, treinamento | - | - | N |
| A1 | Provedores multi-tenant | - | - | N |

## Limitações da verificação

Este mapeamento representa uma análise indicativa da relação entre
configurações de Infraestrutura como Código e requisitos do PCI DSS
v4.0.1. Não constitui uma avaliação formal de conformidade.

As verificações realizadas no experimento são predominantemente
estáticas, utilizando Terraform, Checkov, Trivy, Conftest e Gitleaks.

A presença de recursos declarados no Terraform não comprova sua
implantação, funcionamento ou eficácia operacional.

AWS Config, Security Hub e GuardDuty são apresentados como mecanismos
potenciais de verificação em ambientes implantados, não como fontes
de evidências operacionais efetivamente coletadas neste experimento.

As classificações I, P e N descrevem a qualidade da evidência técnica
disponível no repositório. Nenhuma delas equivale à certificação ou
comprovação integral de atendimento a um requisito PCI DSS.

As correspondências entre controles técnicos e identificadores dos
subrequisitos devem ser confrontadas com o texto oficial do PCI DSS
v4.0.1 antes da consolidação acadêmica.
