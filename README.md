# Avaliação de Controles de Segurança com Infraestrutura como Código na AWSa

**Terraform · AWS · PCI DSS · DevSecOps · Análise Estática · Policy as Code**

> **Tema do TCC:** Avaliação de controles de segurança automatizados com Infraestrutura como Código em ambientes cloud: um estudo de aderência e limitações frente ao PCI DSS.

Este repositório reúne os artefatos de um Trabalho de Conclusão de Curso em Engenharia da Computação. A pesquisa investiga em que medida a **Infraestrutura como Código (IaC)**, utilizando **Terraform** e uma arquitetura de referência na **Amazon Web Services (AWS)**, permite representar e avaliar automaticamente controles técnicos de segurança relacionados ao **PCI DSS**.

O estudo compara **três cenários de configuração** da mesma infraestrutura, utilizando testes Terraform com provedores simulados, análise estática, políticas como código e processamento automatizado dos resultados. **Não há provisionamento de recursos AWS como parte da metodologia experimental.**

> **Escopo de conformidade:** os resultados constituem evidências de avaliação de configurações e regras técnicas. Não representam certificação PCI DSS, Relatório de Conformidade (ROC), Atestado de Conformidade (AOC) ou comprovação de aderência integral. A conformidade depende também de escopo, processos, pessoas, evidências operacionais e avaliação apropriada. Consulte [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md).

## 1. Objetivos da pesquisa

**Objetivo geral:** analisar a aplicabilidade e as limitações da Infraestrutura como Código na implementação e validação automatizada de controles de segurança relacionados ao PCI DSS em ambientes AWS.

**Objetivos específicos:**

1. Identificar controles do PCI DSS pertinentes à camada de infraestrutura em nuvem.
2. Modelar uma arquitetura AWS com módulos Terraform reutilizáveis e três perfis de segurança.
3. Verificar propriedades das configurações por meio de testes automatizados e análise estática.
4. Comparar os achados, as exceções e as diferenças entre os cenários.
5. Identificar limitações das ferramentas e requisitos que dependem de evidências complementares à IaC.

## 2. Um código, três cenários

O mesmo conjunto de módulos (`stack/` e `modules/`) é avaliado com diferentes arquivos de variáveis (`profiles/`). Os perfis foram definidos para comparação experimental e **não correspondem a níveis oficiais de conformidade PCI DSS**.

| Cenário | Perfil | Características principais |
|---|---|---|
| **S1 — Baseline** | `s1-baseline.tfvars` | Linha de base com controles opcionais reduzidos e algumas proteções mantidas por padrão, como ausência de exposição pública do RDS. |
| **S2 — Intermediário** | `s2-intermediate.tfvars` | Acrescenta controles preventivos e de detecção, como WAF, exigência de TLS no banco, Flow Logs, CloudTrail e GuardDuty. |
| **S3 — Reforçado** | `s3-hardened.tfvars` | Amplia a configuração com controles adicionais de monitoramento, auditoria, proteção e disponibilidade, incluindo AWS Config, Security Hub e RDS Multi-AZ. |

A comparação não pressupõe que mais verificações aprovadas impliquem, isoladamente, maior conformidade regulatória. Os achados precisam ser analisados considerando a existência planejada dos recursos, o contexto arquitetural e as limitações de cada ferramenta.

## 3. Arquitetura de referência

A arquitetura é organizada em camadas e implementada por módulos Terraform.

| Módulo | Componentes modelados | Foco da avaliação |
|---|---|---|
| `network` | VPC, sub-redes, NAT Gateways, NACLs, Flow Logs e VPC Endpoints | Segmentação, conectividade e visibilidade de rede |
| `security-baseline` | KMS, CloudTrail, AWS Config, GuardDuty, Security Hub, Inspector e alertas | Auditoria, governança, detecção e criptografia |
| `data` | RDS PostgreSQL, ElastiCache Redis e Secrets Manager | Proteção de dados, segredos, criptografia e disponibilidade |
| `edge` | Route 53, ACM, ALBs público/interno, WAF e logs de acesso | Segurança de entrada, TLS e proteção de aplicações |
| `workload` | ECS Fargate, ECR, IAM por serviço e autoscaling | Segurança de workloads, imagens e permissões |

O diretório `bootstrap/` contém definições auxiliares para infraestrutura de suporte, mas **não é executado para provisionamento neste estudo**.

## 4. Metodologia experimental

A metodologia utiliza uma sequência de verificações executadas sobre os arquivos Terraform e os cenários definidos:

1. **Validação e qualidade:** formatação, validação do Terraform e análise com TFLint.
2. **Testes de infraestrutura:** `terraform test` com `mock_provider`, para verificar propriedades conhecidas durante o planejamento, sem criar recursos AWS.
3. **Análise estática de segurança:** Checkov e Trivy para identificar configurações potencialmente inseguras e recomendações aplicáveis.
4. **Segredos:** Gitleaks para detectar possíveis credenciais ou informações sensíveis no código.
5. **Políticas como código:** Conftest e Rego/OPA, incluindo testes unitários com entradas sintéticas controladas.
6. **Consolidação:** scripts Python para organizar as evidências e comparar os resultados dos três cenários.

**Limitação importante do Conftest:** a avaliação das políticas sobre um plano Terraform real em JSON depende da disponibilidade desse plano. Sem `TF_PLAN_JSON`, essa etapa pode ser registrada como **SKIPPED**. Os testes unitários Rego não devem ser confundidos com validação integral de um plano de infraestrutura.

**Não são executados `terraform apply`, implantação de serviços AWS ou verificações pós-implantação com AWS Config e Security Hub.** A presença desses serviços no código representa a configuração modelada, não a comprovação de seu funcionamento em uma conta AWS.

## 5. Ferramentas

| Ferramenta | Finalidade |
|---|---|
| Terraform | Modelagem IaC, validação e testes com providers simulados |
| TFLint | Análise de qualidade e boas práticas de Terraform |
| Checkov | Análise estática de configurações de segurança |
| Trivy | Identificação de configurações potencialmente inseguras |
| Conftest + OPA/Rego | Políticas personalizadas e testes unitários |
| Gitleaks | Detecção de possíveis segredos |
| Python 3 | Consolidação e comparação dos resultados |
| Git/GitHub | Versionamento e rastreabilidade dos experimentos |

## 6. Estrutura do repositório

```text
.
├── bootstrap/              # Infraestrutura auxiliar modelada (não provisionada)
├── modules/
│   ├── network/            # Rede e segmentação
│   ├── security-baseline/  # Controles de segurança e auditoria
│   ├── data/               # Bancos, cache e segredos
│   ├── edge/               # ALBs, TLS, DNS e WAF
│   └── workload/           # ECS, ECR e IAM
├── stack/                  # Composição dos módulos e testes Terraform
│   └── tests/              # Testes dos cenários S1, S2 e S3
├── profiles/               # Arquivos .tfvars dos três cenários
├── policy/                 # Políticas e testes Rego
├── scripts/                # Validações e comparação de resultados
├── docs/                   # Arquitetura, protocolo, PCI DSS e limitações
├── .github/workflows/      # Configurações de CI, quando presentes
├── Makefile                # Comandos de automação
└── README.md
```

## 7. Como reproduzir os experimentos

### Pré-requisitos

Instale Terraform, Python 3 e as ferramentas utilizadas pelo pipeline: TFLint, Checkov, Trivy, Conftest e Gitleaks. A disponibilidade de cada ferramenta pode afetar a execução das etapas correspondentes.

### Validação de um cenário

```bash
make fmt
make validate SCENARIO=s3-hardened
make test SCENARIO=s3-hardened
make scan SCENARIO=s3-hardened
```

### Bateria completa dos três cenários

```bash
make all-scenarios
```

O pipeline registra as saídas em diretórios por cenário e execução, além de gerar relatórios comparativos, incluindo `evidence/comparison.md`, `evidence/comparison.csv` e `evidence/failed_checks_diff.csv`. A pasta `evidence/` pode estar excluída do versionamento; consulte `.gitignore`.

### Testes Terraform com provedores simulados

```bash
terraform -chdir=stack init -backend=false

terraform -chdir=stack test \
  -filter=tests/s1_baseline.tftest.hcl \
  -var-file=../profiles/s1-baseline.tfvars

terraform -chdir=stack test \
  -filter=tests/s2_intermediate.tftest.hcl \
  -var-file=../profiles/s2-intermediate.tfvars

terraform -chdir=stack test \
  -filter=tests/s3_hardened.tftest.hcl \
  -var-file=../profiles/s3-hardened.tfvars
```

Esses testes executam `command = plan` com providers simulados e **não provisionam recursos AWS**.

### Testes unitários de políticas Rego

```bash
conftest verify -p policy
```

Os testes unitários verificam comportamentos específicos das políticas em entradas controladas. Não substituem uma avaliação completa de um ambiente implantado.

## 8. Resultados e observações metodológicas

Os experimentos permitem comparar a quantidade de verificações aprovadas, reprovadas e ignoradas, bem como os achados do Trivy e os controles planejados em cada cenário. Os resultados quantitativos completos devem ser consultados nos relatórios gerados para a execução correspondente, considerando as versões das ferramentas e o commit analisado.

### Variabilidade observada no Checkov

Durante uma investigação com **Checkov 3.4.3**, seis execuções do cenário S1 apresentaram **355 ou 372 verificações aprovadas**, mantendo **25 reprovadas e 21 ignoradas**. As 17 aprovações adicionais estavam associadas a declarações de recursos condicionais do bucket de auditoria em `modules/security-baseline/audit_bucket.tf`.

A condição de criação é:

```hcl
create_audit_bucket = var.enable_cloudtrail || var.enable_config
```

Testes Terraform independentes confirmaram as quantidades planejadas: **S1 = 0**, **S2 = 1** e **S3 = 1** instância do bucket. A causa interna da variação do Checkov **não foi determinada**; portanto, ela não deve ser apresentada como um defeito comprovado da ferramenta nem como uma mudança real de segurança.

Esse caso ilustra por que contagens brutas de verificações não equivalem diretamente à quantidade de controles efetivamente presentes ou à conformidade PCI DSS.

## 9. Relação com o PCI DSS

O mapeamento dos controles estudados está em [`docs/PCI-DSS-MAPPING.md`](docs/PCI-DSS-MAPPING.md). Entre os temas avaliados estão segmentação de rede, criptografia, proteção de credenciais, comunicações seguras, registro de eventos, retenção de logs e monitoramento.

**Implementar uma configuração, obter aprovação em um scanner e demonstrar conformidade regulatória são atividades distintas.** Requisitos organizacionais, operacionais, documentais e de eficácia dos controles podem depender de evidências que não são obtidas pela análise de Terraform.

## 10. Limitações e escopo

- A infraestrutura **não é implantada** na AWS, evitando custos de provisionamento.
- Não há validação de comportamento em tempo de execução, conectividade real ou integração operacional dos serviços.
- Os testes com mocks verificam propriedades declaradas e planejadas, não a existência dos recursos em nuvem.
- As ferramentas de análise estática podem apresentar falsos positivos, falsos negativos, verificações ignoradas e resultados dependentes do contexto.
- A pesquisa não constitui auditoria formal PCI DSS nem substitui avaliação conduzida por profissionais habilitados.

Detalhes adicionais estão em [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md) e [`docs/EXPERIMENT-PROTOCOL.md`](docs/EXPERIMENT-PROTOCOL.md).

## 11. Documentação complementar

- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — arquitetura de referência.
- [`docs/EXPERIMENT-PROTOCOL.md`](docs/EXPERIMENT-PROTOCOL.md) — protocolo de execução e coleta de evidências.
- [`docs/PCI-DSS-MAPPING.md`](docs/PCI-DSS-MAPPING.md) — relação entre requisitos e controles estudados.
- [`docs/LIMITATIONS.md`](docs/LIMITATIONS.md) — delimitações e restrições da pesquisa.
- [`docs/WELL-ARCHITECTED.md`](docs/WELL-ARCHITECTED.md) — considerações de arquitetura AWS.
- [`docs/decisions/`](docs/decisions/) — registros de decisões arquiteturais.

## 12. Autores

**João Guilherme Caetano dos Santos**  
**João Victor Mendonça da Silva**

**Curso:** Engenharia da Computação  
**Instituição:** Centro Universitário Maurício de Nassau (UNINASSAU)

---

*Infraestrutura como Código contribui para a padronização e a avaliação de controles técnicos, mas a conformidade exige evidências além do código.*
