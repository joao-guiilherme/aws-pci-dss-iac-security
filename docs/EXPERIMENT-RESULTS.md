# Resultados experimentais — avaliação de controles de segurança IaC

> Documento técnico para inclusão em `docs/EXPERIMENT-RESULTS.md` no repositório [aws-pci-dss-iac-security](https://github.com/joao-guiilherme/aws-pci-dss-iac-security). Data da coleta: 8 de novembro de 2026. **Escopo:** análise estática, testes com providers simulados e CI; sem provisionamento AWS.

## 1. Objetivo e delimitação

Avaliar a capacidade de definições de Infraestrutura como Código (IaC), escritas em Terraform e direcionadas à AWS, de representar e permitir verificações automatizadas de controles técnicos de segurança associados ao PCI DSS. Os resultados representam achados das ferramentas sobre código-fonte e testes simulados; **não** demonstram implantação, efetividade operacional ou conformidade integral ao PCI DSS. Os três perfis são categorias experimentais, não níveis oficiais de conformidade.

## 2. Repositório, arquitetura e cenários

**Repositório:** https://github.com/joao-guiilherme/aws-pci-dss-iac-security

**Diretórios:** `stack/` (composição Terraform), `modules/` (módulos), `profiles/` (variáveis de cenários), `bootstrap/` (infraestrutura auxiliar modelada, não implantada), `policy/` (Rego/Conftest), `scripts/` (coleta e comparação), `.github/workflows/iac-security.yml` (CI) e `docs/` (protocolo, mapeamentos e limitações).

| Módulo | Componentes AWS modelados | Dimensões analisáveis |
|---|---|---|
| `network` | VPC, sub-redes, NACL, NAT, VPC Flow Logs e endpoints | Segmentação, regras de rede e registro de tráfego |
| `security-baseline` | KMS, CloudTrail, AWS Config, GuardDuty, Security Hub, Inspector | Criptografia, auditoria e detecção configuradas no código |
| `data` | RDS PostgreSQL, Redis/ElastiCache, Secrets Manager | Criptografia, autenticação, disponibilidade e segredos |
| `edge` | Route 53, ACM, ALB, WAF | TLS, exposição, políticas de entrada e proteção de borda |
| `workload` | ECS Fargate, ECR, IAM e autoscaling | Privilégios, workloads e configurações de execução |

- **S1 — Baseline:** configurações iniciais e menor conjunto de controles opcionais; não é deliberadamente público em todos os componentes.
- **S2 — Intermediário:** introduz controles preventivos e de detecção adicionais.
- **S3 — Hardened:** amplia controles de proteção, monitoramento, auditoria e disponibilidade.

O código base é compartilhado; cada cenário utiliza um arquivo `profiles/<cenario>.tfvars`. Verificar os valores exatos nos perfis antes de atribuir a eles a resolução de um achado específico.

## 3. Ferramentas e versões

| Ferramenta | Versão utilizada / referência | Função no estudo |
|---|---|---|
| Terraform | **1.17.1** | Validação HCL e `terraform test` com providers simulados |
| AWS provider Terraform | **5.100.0** (ambiente local) | Esquema dos recursos AWS, sem criação real |
| Random provider Terraform | **3.9.1** (ambiente local) | Provider auxiliar das definições |
| Checkov | **3.4.3** | Análise estática de políticas de segurança IaC |
| Trivy | **0.76.2** | Análise de configurações incorretas (`trivy config`) |
| Conftest | **0.56.0** | Testes de políticas Rego sobre entradas controladas |
| OPA | **0.69.0** (ambiente local) | Motor de avaliação de políticas Rego |
| TFLint | **0.65.0** | Lint de Terraform |
| Gitleaks | **8.21.2** | Identificação de segredos em repositório/histórico |
| Python | **3.14.4** | Consolidação dos resultados |
| GitHub Actions | Serviço de CI; workflow versionado | Execução automatizada, matriz S1/S2/S3 e publicação de artefatos |

**Reprodutibilidade:** o workflow fixa Terraform, Checkov e Trivy, mas a versão exata de ferramentas instaladas por actions e a imagem `ubuntu-latest` podem variar; registre versões, commit e data de execução. As versões de providers listadas acima referem-se ao ambiente local e devem ser verificadas no lockfile antes da publicação final.

## 4. Procedimento experimental

1. Validar o código (`terraform fmt -recursive -check`, `terraform -chdir=stack validate`) e analisar com TFLint.
2. Executar `terraform test` com providers simulados para cada perfil, mais os testes de validação.
3. Executar Checkov sobre o repositório com `--framework terraform --var-file profiles/<cenario>.tfvars --output json`.
4. Executar Trivy sobre `stack` com `--tf-vars profiles/<cenario>.tfvars --format json`.
5. Executar Gitleaks e `conftest verify -p policy`.
6. Registrar logs, JSON, resumo, metadados e hashes SHA-256 por cenário; consolidar em CSV e Markdown.
7. Repetir as análises Checkov/Trivy no GitHub Actions, com matriz de três cenários, e armazenar artefatos para auditoria.

**Comandos locais reproduzíveis:**

```bash
terraform fmt -recursive -check
terraform -chdir=stack init -backend=false -input=false
terraform -chdir=stack validate
for s in s1-baseline s2-intermediate s3-hardened; do
  terraform -chdir=stack test -filter="tests/${s//-/_}.tftest.hcl" -var-file="../profiles/${s}.tfvars"
done
terraform -chdir=stack test -filter=tests/validation.tftest.hcl -var-file=../profiles/s3-hardened.tfvars
conftest verify -p policy
make all-scenarios
```

**Proibição metodológica:** não executar `terraform apply` ou `make plan`. O alvo `make plan` foi desabilitado. O job remoto `plan-policy`, que usava AWS OIDC e plano real, foi removido. Testes simulados não são evidência de implantação.

## 5. Resultados — artefatos GitHub Actions (fonte principal deste relatório)

Artefatos examinados: `evidence-s1-baseline.zip`, `evidence-s2-intermediate.zip`, `evidence-s3-hardened.zip`, `gitleaks-results.sarif.zip`.

| Indicador | S1 | S2 | S3 |
|---|---:|---:|---:|
| Checkov: aprovados | 355 | 483 | 545 |
| Checkov: reprovados | 25 | 20 | 11 |
| Checkov: ignorados | 21 | 21 | 21 |
| Checkov: erros de parsing (resumo) | 0 | 0 | 0 |
| Checkov: aprovação entre aprovados + reprovados | 93,4% | 96,0% | 98,0% |
| Trivy: CRITICAL | 6 | 4 | 0 |
| Trivy: HIGH | 1 | 2 | 2 |
| Trivy: MEDIUM | 3 | 1 | 0 |
| Trivy: LOW | 6 | 4 | 3 |
| **Trivy: total de achados FAIL** | **16** | **11** | **5** |

**Cálculo:** entre S1 e S3, as reprovações Checkov diminuíram de 25 para 11: `(25−11)/25 × 100 = 56%`. Os achados Trivy diminuíram de 16 para 5: `(16−5)/16 × 100 = 68,75%`. O número de achados CRITICAL do Trivy diminuiu de seis para zero. Essas são comparações de **contagens observadas**, não percentuais de conformidade PCI DSS ou prova causal isolada.

**Taxa Checkov:** `aprovados/(aprovados+reprovados)×100`, excluindo verificações ignoradas. O S1 remoto tem 355 aprovações, portanto **93,4%**; o S1 local teve 372 aprovações, portanto **93,7%**.

**Diferença de reprodutibilidade:** execução local S1: 372 aprovados, 25 reprovados, 21 ignorados; GitHub Actions S1: 355 aprovados, 25 reprovados, 21 ignorados. S2 e S3 tiveram as mesmas contagens nas duas execuções apresentadas. A causa das 17 aprovações adicionais locais **não foi determinada**. Investigar diferenças de caminhos, ambiente, interpretação de condicionais e recursos efetivamente avaliados antes de atribuir causalidade. Não misturar a taxa S1 local (93,7%) com a tabela de CI (93,4%).

**Testes locais:** seis casos `terraform test` aprovados (dois S1, um S2, um S3, dois de validação), e dois testes unitários Conftest/Rego aprovados. Terraform fmt e validate aprovados. O workflow remoto mostrou cinco jobs bem-sucedidos: `static`, três instâncias de `scan` e `secrets`, com quatro artefatos publicados. O SARIF Gitleaks enviado apresentou zero resultados de vazamento.

### Resultados dos planejamentos simulados

Foram executados testes automatizados do Terraform utilizando
providers simulados (*mock providers*) e operações de planejamento,
sem autenticação ou provisionamento na AWS.

| Indicador | S1 — Baseline | S2 — Intermediate | S3 — Hardened |
|---|---:|---:|---:|
| Recursos previstos para criação | 128 | 186 | 290 |
| Tipos distintos de recursos | 37 | 59 | 79 |
| Testes de planejamento aprovados | 2 | 1 | 1 |

Entre os cenários S1 e S3, observou-se aumento de 162 recursos
previstos para criação, equivalente a aproximadamente 126,6%.

No cenário S3, destacaram-se 36 regras AWS Config,
22 regras de NACL, sete alarmes CloudWatch e sete filtros
de métricas associados a logs.

A ampliação dos recursos representa maior diversidade de
componentes e mecanismos de segurança declarados, mas não
comprova conformidade operacional com o PCI DSS v4.0.1.

Os testes foram realizados com providers simulados e não
demonstram aceitação das configurações pelas APIs da AWS,
implantação efetiva ou eficácia operacional dos controles.

**Evidências locais:**
`evidence/mock-plans/resource-summary.csv`,
`evidence/mock-plans/resource-details.csv` e
`evidence/mock-plans/s1-baseline.txt`,
`evidence/mock-plans/s2-intermediate.txt`,
`evidence/mock-plans/s3-hardened.txt`.

## 6. Interpretação técnica e limitações

1. **Checkov:** detecta regras em arquivos IaC; a ausência de um alerta não comprova proteção efetiva. Um aviso de interpretação de string JDBC PostgreSQL apareceu em `checkov.stderr` e deve ser relatado, apesar do resumo indicar zero erros de parsing. Contagens de checks podem mudar conforme o conjunto de recursos avaliados.
2. **Trivy:** identifica configurações incorretas em HCL; com `exit-code` zero, pode terminar com status de processo bem-sucedido mesmo diante de achados. O resultado deve ser extraído do JSON (`Misconfigurations` com `Status=FAIL`).
3. **TFLint:** examina sintaxe, regras e boas práticas, não é certificador PCI DSS.
4. **Gitleaks:** resultado zero significa ausência de correspondências encontradas no escopo examinado, não garantia de inexistência de segredos em toda a história ou em serviços externos.
5. **Conftest/OPA:** foram executados testes unitários Rego; a etapa de aplicação das políticas sobre `plan.json` real permaneceu `SKIPPED`, porque não foi gerado plano real.
6. **Terraform mock providers:** os testes verificam propriedades das configurações com recursos simulados, não a aceitação das APIs AWS nem o comportamento de recursos implantados.
7. **Comparação por recurso:** `scripts/compare_scenarios.py` distingue `PASS`, `FAIL`, `SKIPPED` e `NOT_EVALUATED`, e normaliza de modo controlado dois aliases observados (`GuardDuty this/[0]` e `RDS replica/[0]`). Confirmar a equivalência semântica desses aliases no código; não interpretar `NOT_EVALUATED` como aprovação.
8. **Risco e conformidade:** checks automatizados não substituem evidências de processos, escopo do ambiente de dados de cartões (CDE), gestão de acesso humano, gestão de incidentes, testes operacionais, monitoramento real, revisão de políticas ou auditoria formal.
9. **PCI DSS:** este estudo adota o PCI DSS v4.0.1 como referência normativa. A correspondência entre requisitos e controles deve ser conferida no documento `docs/PCI-DSS-MAPPING.md`.

## 7. Evidências — roteiro de figuras, tabelas e legendas

| ID | Onde inserir no TCC | Evidência | Como obter | Legenda sugerida |
|---|---|---|---|---|
| E01 | §3.1 / §3.2 | Estrutura do repositório e módulos | `find modules stack profiles policy scripts -maxdepth 2 -type f | sort` ou captura do GitHub Code | *Figura 1 — Organização dos módulos e perfis da infraestrutura modelada* |
| E02 | §3.2 | Três perfis | Captura dos arquivos `profiles/s1-baseline.tfvars`, `s2-intermediate.tfvars`, `s3-hardened.tfvars` com parâmetros selecionados | *Figura 2 — Perfis experimentais de configuração Terraform* |
| E03 | §3.2 | Testes simulados | `terraform -chdir=stack test -filter=tests/s3_hardened.tftest.hcl -var-file=../profiles/s3-hardened.tfvars` | *Figura 3 — Testes Terraform com provider simulado no cenário S3* |
| E04 | §3.2 | Testes Rego | `conftest verify -p policy` | *Figura 4 — Resultado dos testes unitários das políticas Rego* |
| E05 | §4 | Comparação de achados | Tabela do §5 baseada nos JSON do CI; gráfico de barras Checkov/Trivy | *Tabela 1 — Comparação quantitativa de achados nos três cenários* |
| E06 | §4 | Exemplo de check reprovado | Extrair do JSON `check_id`, `check_name`, `resource`, `file_path` e status; evitar expor dados sensíveis | *Quadro 1 — Exemplo de regra de segurança reprovada em configuração IaC* |
| E07 | §4 | Pipeline GitHub Actions | Captura da execução com os cinco jobs verdes e quatro artefatos | *Figura 5 — Execução automatizada dos testes e scanners no GitHub Actions* |
| E08 | §4 | Artefatos por cenário | Captura da lista de downloads na aba Actions e dos arquivos ZIP | *Figura 6 — Artefatos de evidência produzidos pelo pipeline* |
| E09 | §4 / limitações | Divergência S1 local/CI | Tabela de 372 vs 355 aprovações, mantendo 25 falhas | *Tabela 2 — Variação observada nas verificações aprovadas pelo Checkov* |
| E10 | §4 / limitações | Aviso de interpretação Checkov | `cat evidence/s1-baseline/latest/checkov.json.stderr` ou `checkov.stderr` do ZIP | *Figura 7 — Aviso de interpretação de expressão pelo Checkov* |

**Fonte sugerida sob figuras e tabelas:** “Fonte: Elaborado pelos autores (2026), com base nos relatórios do projeto aws-pci-dss-iac-security.” Para screenshots do GitHub, citar o repositório e o commit da execução. Registrar o hash de commit com `git rev-parse HEAD` e URL da execução do Actions: https://github.com/joao-guiilherme/aws-pci-dss-iac-security/actions/runs/42456315384.

**Comandos de coleta de metadados (sem AWS):**

```bash
git rev-parse HEAD
git status --short
terraform version
checkov --version
trivy --version
conftest --version
tflint --version
gitleaks version
python3 --version
cat evidence/s1-baseline/latest/summary.csv
cat evidence/comparison.md
head -n 20 evidence/failed_checks_diff.csv
```

Os arquivos `evidence/` podem estar ignorados pelo Git; se não forem versionados, mantenha cópia arquivada dos ZIPs do GitHub Actions e registre sua origem. Evite capturas com tokens, credenciais, endpoints privados ou identificadores de conta.

## 8. Conclusão parcial

A comparação das configurações modeladas mostrou diminuição dos achados reportados por Checkov e Trivy à medida que os cenários incorporaram controles adicionais. A automação proporcionou verificações reproduzíveis e evidências versionáveis, mas a permanência de achados no S3, a divergência S1 entre ambientes e a ausência de implantação demonstram limites claros. Os resultados apoiam a análise de **configuração declarada** e não a afirmação de conformidade operacional ou certificação PCI DSS.

## 9. Referências e rastreabilidade

- Repositório: https://github.com/joao-guiilherme/aws-pci-dss-iac-security
- Workflow: `.github/workflows/iac-security.yml`.
- Protocolo: `docs/EXPERIMENT-PROTOCOL.md`.
- Mapeamento: `docs/PCI-DSS-MAPPING.md`.
- Limitações: `docs/LIMITATIONS.md`.
- Fontes primárias dos números: quatro arquivos ZIP do GitHub Actions enviados em 08/11/2026.
- Execução GitHub Actions: [Execução #42456315384](https://github.com/joao-guiilherme/aws-pci-dss-iac-security/actions/runs/42456315384) — commit `c9fe505f4eaa5bd19c08f68b32a2b13afadc1862`.
- Referência normativa PCI DSS: PCI Security Standards Council (PCI SSC). *Payment Card Industry Data Security Standard (PCI DSS), v4.0.1*. https://www.pcisecuritystandards.org/document_library/.


**Commit de referência:** `c9fe505f4eaa5bd19c08f68b32a2b13afadc1862` (branch `main`, antes desta atualização documental).
