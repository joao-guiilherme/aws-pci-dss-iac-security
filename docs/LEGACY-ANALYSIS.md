# Análise do código legado de referência (anonimizada)

> Use esta análise como "cenário 0" ou como seção de *antes/depois*. **Antes de citar no TCC, confirme
> autorização da organização de origem e mantenha tudo anonimizado** (sem nomes, domínios, IPs ou contas).

## Estrutura original
Um módulo único com ~13 arquivos `.tf`, dois ambientes (`homol`, `prod`), quatro serviços em arquivos
quase idênticos (cópia/colagem), provider AWS 4.23, state em S3 sem lock/criptografia declarados.

## Achados e correção no novo código
| # | Achado no legado | Risco / requisito | Correção |
|---|---|---|---|
| 1 | Dados da organização embutidos (IP público, CIDRs de escritório, buckets, domínios) | Vazamento de informação de rede (PCI 1.2) | Tudo parametrizado; exemplos genéricos |
| 2 | RDS com `publicly_accessible` configurável e `true` em homologação | PCI 1.4.2 | Sempre `false`; camada de dados sem rota default |
| 3 | `skip_final_snapshot = true`, single-AZ, sem logs/pgaudit, sem CMK | PCI 3.5.1, 10.2.1; Reliability | Multi-AZ, snapshot final, pgaudit/logs, CMK (S3) |
| 4 | Senha do banco via `random_password` no state | PCI 8.6.2/3.6 | `manage_master_user_password` |
| 5 | Uma role ECS para execução e tarefa com `AmazonSSMReadOnlyAccess` (lê **todos** os parâmetros) | PCI 7.2 | Roles por serviço; acesso só aos segredos do serviço |
| 6 | SGs com `egress 0.0.0.0/0` em protocolo `-1` em todos os recursos | PCI 1.3.2 | Egress mínimo por referência de SG |
| 7 | SG do ECS aceita todos os protocolos dos SGs dos ALBs | PCI 1.2.5 | Somente a porta do serviço |
| 8 | ALB "interno" é `internet-facing` restrito por IP | PCI 1.4.1 | `internal = true` em subnets privadas |
| 9 | Listener HTTP aberto para 0.0.0.0/0 | PCI 4.2.1 | Somente 443 + TLS 1.2/1.3 |
| 10 | Sem WAF, sem access logs, sem proteção contra deleção no ALB | PCI 6.4.2, 10.2 | WAFv2, logs, deletion protection |
| 11 | Sem CloudTrail/Config/GuardDuty/Security Hub/Flow Logs/KMS no código | PCI 10.x, 11.5 | Módulo `security-baseline` |
| 12 | Health check aceita `200-499` | Disponibilidade mascarada | `200-399` |
| 13 | Dois target groups com o mesmo nome (`payments-api-<env>`) | Falha de apply | Nome derivado da chave do serviço |
| 14 | Imagens `:latest` com ECR imutável | Rastreabilidade (PCI 6.5) | `image_tag` explícito por release |
| 15 | VPC endpoints `ecs-agent`/`ecs-telemetry` (EC2 launch type) em cluster Fargate | Custo sem benefício | Endpoints ECR/Logs/Secrets/S3 |
| 16 | Variável `azs` default com typo (`eu-east-1a`) | Erro operacional | Validação (>= 2 AZs) |
| 17 | 4 arquivos de serviço duplicados | Padronização/risco de divergência | `for_each` sobre catálogo |
| 18 | Retenção de logs 90 d (default) | PCI 10.5.1 (12 meses) | 400 d no S3 |
| 19 | Provider 4.23 e sem `required_version` | Segurança da cadeia | `>= 5.90, < 6.0`, Terraform >= 1.10 |
| 20 | Sem tags de escopo (CDE) / sem `default_tags` | Inventário (PCI 12.5.1) | `default_tags` com `PCIScope`, `Scenario` |
