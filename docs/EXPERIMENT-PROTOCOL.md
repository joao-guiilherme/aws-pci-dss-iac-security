# Protocolo experimental

## Questões de pesquisa
- **QP1** A IaC consegue implementar controles técnicos relevantes do PCI DSS na AWS? Quais?
- **QP2** A IaC consegue *validar* esses controles automaticamente (antes e depois do deploy)?
- **QP3** Quais requisitos ficam fora do alcance e por quê?

## Variável independente
Nível de aplicação de controles: S1 (baseline), S2 (intermediário), S3 (hardened) - ver `profiles/`.

## Métricas (variáveis dependentes)
| Critério do resumo | Métrica | Fonte |
|---|---|---|
| Padronização | Nº de arquivos/recursos duplicados vs. legado; mesmo módulo reutilizado nos 3 cenários | `docs/LEGACY-ANALYSIS.md`, diff dos perfis |
| Rastreabilidade | Commit, hash do perfil, versões das ferramentas, SHA-256 das saídas | `evidence/*/*/metadata.env`, `SHA256SUMS.txt` |
| Redução de falhas | Nº de checks reprovados (Checkov/Trivy) por cenário; severidades Trivy | `evidence/comparison.csv`, `failed_checks_diff.csv` |
| Evidências técnicas | Config rules, achados Security Hub PCI v4.0.1, GuardDuty, saídas `terraform test`/Conftest | `evidence/*/aws-*/`, `test.txt`, `conftest.json` |
| Cobertura PCI | Requisitos com cobertura Total/Parcial/Nenhuma | `docs/PCI-DSS-MAPPING.md` |

## Procedimento (por cenário)
1. `make validate test scan SCENARIO=<c>` (sem credenciais).
2. `terraform plan` + `conftest` (com credenciais de laboratório).
3. `apply` em conta isolada; aguardar 24 h para Config/Security Hub avaliarem.
4. `./scripts/collect-aws-evidence.sh <c>`.
5. `terraform destroy`.
6. Repetir para S1, S2, S3; `python3 scripts/compare_scenarios.py`.
7. (Recomendado) Rodar as mesmas ferramentas sobre o código **legado** anonimizado como "cenário 0".

## Análise
Tabela de falhas por cenário; matriz requisito x mecanismo (implementa / valida / ambos / nenhum); discussão dos
skips e das limitações (`docs/LIMITATIONS.md`).
