# tcc-pci-iac-aws

Infraestrutura como Código (Terraform) em AWS usada como **objeto de estudo** do TCC
*"Avaliação de controles de segurança automatizados com Infraestrutura como Código em ambientes cloud:
um estudo de aderência e limitações frente ao PCI DSS"*.

> **Aviso:** este repositório demonstra e mede controles técnicos automatizáveis. **Ele não certifica
> conformidade PCI DSS.** Conformidade depende de processos, pessoas, escopo, evidências e avaliação por
> QSA. Veja `docs/LIMITATIONS.md`.

## Ideia central: um código, três níveis de controle

O mesmo código (`stack/` + `modules/`) é aplicado com três perfis de variáveis (`profiles/`):

| Cenário | Perfil | Descrição |
|---|---|---|
| S1 | `s1-baseline.tfvars` | Funciona, mas só com controles mínimos (linha de base) |
| S2 | `s2-intermediate.tfvars` | Controles preventivos (CMK, WAF, TLS 1.2+, flow logs, CloudTrail, GuardDuty) |
| S3 | `s3-hardened.tfvars` | Tudo que é automatizável por IaC (detecção, alertas, Multi-AZ, pgaudit, Security Hub PCI...) |

Cada cenário é submetido às mesmas verificações (fmt/validate, tflint, Checkov, Trivy, `terraform test`,
OPA/Conftest, e — após o apply — AWS Config e Security Hub PCI DSS v4.0.1). Os resultados são comparados por
`scripts/compare_scenarios.py`.

## Estrutura

```
.
├── bootstrap/            # state remoto (S3+KMS, lock nativo) e role OIDC do GitHub (executar 1x)
├── modules/
│   ├── network/          # VPC 3 camadas, NAT, NACL de dados, flow logs, VPC endpoints
│   ├── security-baseline/# KMS, CloudTrail, Config (+regras PCI), GuardDuty, Security Hub, Inspector, alertas
│   ├── data/             # RDS PostgreSQL, ElastiCache Redis, Secrets Manager
│   ├── edge/             # Route 53, ACM, ALB público/interno, WAFv2, logs de acesso
│   └── workload/         # ECS Fargate, ECR, IAM por serviço, autoscaling (for_each sobre um catálogo)
├── stack/                # módulo raiz: compõe os módulos; testes em stack/tests
├── profiles/             # s1 / s2 / s3 (.tfvars)
├── policy/               # políticas OPA (Conftest) com referência a requisitos PCI
├── scripts/              # run-checks.sh, compare_scenarios.py, collect-aws-evidence.sh
├── docs/                 # arquitetura, mapeamento PCI, Well-Architected, protocolo, limitações, análise do legado
├── .github/workflows/    # pipeline de segurança (CI)
└── Makefile
```

## Como usar

Ferramentas: Terraform >= 1.10, tflint, checkov, trivy, conftest, gitleaks (opcionais conforme o alvo), AWS CLI.

```bash
# 0) Formate e valide (sem credenciais)
make fmt
make validate SCENARIO=s3-hardened

# 1) Testes com provider mock (sem credenciais) e varredura estática
make test SCENARIO=s3-hardened
make scan SCENARIO=s3-hardened

# 2) Bateria completa + evidências rastreáveis (hash, versões, commit) dos 3 cenários
make all-scenarios        # grava em evidence/<cenario>/<timestamp>/ e gera evidence/comparison.md

# 3) (Opcional, exige conta AWS de laboratório)
terraform -chdir=bootstrap init && terraform -chdir=bootstrap apply
cp profiles/common.auto.tfvars.example stack/terraform.tfvars   # edite conta, domínio, e-mail
terraform -chdir=stack init \
  -backend-config="bucket=<state_bucket>" -backend-config="region=sa-east-1" \
  -backend-config="key=scenarios/s3-hardened/terraform.tfstate"
terraform -chdir=stack plan  -var-file=../profiles/s3-hardened.tfvars -out=tfplan
terraform -chdir=stack show -json tfplan > plan.json && conftest test plan.json -p policy
terraform -chdir=stack apply tfplan
./scripts/collect-aws-evidence.sh s3-hardened sa-east-1
```

Custos: o S3 gera NAT x2, Multi-AZ, réplica, Config, GuardDuty, Security Hub. **Destrua após coletar evidências**
(`terraform destroy`). Estime antes com `infracost`.

## Pontos de atenção antes do primeiro `apply`

1. `domain_name` precisa ser um domínio seu; delegue os NS exibidos na saída `dns_name_servers`, senão o ACM não valida.
2. GuardDuty, Config, Security Hub e Access Analyzer são recursos únicos por conta/região: se já existirem, importe-os (`terraform import`) ou desligue a flag correspondente.
3. Os segredos de aplicação (`jwt-signing-key`, `aes-crypto-key`, `aes-crypto-salt`) são criados **vazios**; preencha com
   `aws secretsmanager put-secret-value`. As tasks só sobem depois disso e de uma imagem enviada ao ECR.
4. Fixe as versões das GitHub Actions por SHA (supply chain) ao publicar o repositório.
