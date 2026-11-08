# Limitações da IaC frente ao PCI DSS (insumo para a discussão do TCC)

## 1. O que a IaC **não** consegue fazer
| Tema | Por quê |
|---|---|
| Políticas e procedimentos (Req. 12), treinamento, resposta a incidentes | São processos organizacionais, não recursos de nuvem |
| Definição de escopo do CDE e fluxos de dados de cartão (Req. 1.2.3/1.2.4, 12.5.2) | Exige análise e diagrama; IaC só descreve o que foi decidido |
| Varreduras ASV externas, pentest, revisão semestral de regras (Req. 11.3/11.4, 1.2.7) | Atividades periódicas com terceiros/pessoas |
| Revisão diária de logs e triagem de alertas (Req. 10.4) | IaC cria alertas; alguém precisa agir |
| Usuários e permissões **dentro** do banco (Req. 7/8) e `CREATE EXTENSION pgaudit` | Exigem acesso à camada de dados (provider de DB/rede), fora do plano AWS |
| Gestão de chaves de aplicação (3.6/3.7): geração, custódia dividida, rotação | Os valores não devem estar no código; só o container do segredo é provisionado |
| Segurança do código da aplicação (Req. 6.2) e dos pipelines de build | Fora do escopo da infraestrutura |
| Comprovação de conformidade | Somente QSA/AOC; IaC gera **evidência técnica**, não certificação |

## 2. Limitações **técnicas** observadas no código
| Item | Detalhe | Mitigação adotada |
|---|---|---|
| Token do Redis no state | `random_password` grava o valor no state | State em S3 com CMK, versionado, acesso restrito; evolução: *write-only attributes*/ephemeral resources |
| ALB -> tarefa em HTTP | TLS fim-a-fim exige certificado na aplicação | Tráfego em subnets privadas, SG por referência; exceção `CKV_AWS_378` documentada |
| Egress HTTPS `0.0.0.0/0` | Sem firewall de egress, não há allowlist por FQDN | Variável `egress_allowed_cidrs`; evolução: AWS Network Firewall |
| Logs de ALB | Só SSE-S3 (não aceita SSE-KMS) | Exceção `CKV_AWS_145` documentada; bucket privado, SSL-only |
| Plan JSON com valores "known after apply" | Políticas OPA não enxergam policies IAM com ARNs computados | Checkov (estático) cobre as policies; `terraform test` cobre posturas |
| Recursos únicos por conta | GuardDuty/Config/Security Hub podem já existir | Flags por serviço; `terraform import` |
| Rotação automática | Redis e segredos de aplicação sem rotação nativa | Processo manual / Lambda de rotação (trabalho futuro) |
| Object Lock | Dificulta `destroy` do laboratório | Desligado por padrão (`audit_bucket_object_lock`) |
| DNSSEC / query logging do Route 53 | Exigem recursos em us-east-1 e registrador | Fora do escopo; exceções documentadas |
| ALB 80 -> 443 | Removido para evitar `0.0.0.0/0` na porta 80 | Conflito entre usabilidade e regra de scanner: discutir |

## 3. Falsos positivos / divergências entre ferramentas
Checkov, Trivy, Config e Security Hub têm catálogos diferentes e podem divergir. Para cada exceção
(`#checkov:skip=ID:justificativa`) há justificativa inline. No TCC, trate cada skip como **achado a discutir**,
não como ruído.

## 4. Ameaças à validade do estudo
- Mapeamento IaC -> PCI é **indicativo** (interpretação do autor); valide com o texto oficial do PCI DSS v4.0.1.
- Um único provedor (AWS), uma arquitetura de referência, três perfis: resultados não generalizam.
- Ferramentas mudam de versão e catálogo: registre versões (`metadata.env`) em cada rodada.
- Não houve avaliação por QSA.
