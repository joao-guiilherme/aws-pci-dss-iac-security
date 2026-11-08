# Relatorio de analise experimental

## Identificacao

Repositorio: aws-pci-dss-iac-security
Commit analisado: bfb50658c10d612ce85addfd8f0940796990dc29
Cenarios: S1 Baseline, S2 Intermediate, S3 Hardened

## Metodologia

Analise estatica de configuracoes Terraform com Checkov e Trivy.

Testes declarativos executados com terraform test e provedores
simulados, sem provisionamento de infraestrutura AWS.

## Resultados Checkov

- s1-baseline: recursos=159, PASS=355, FAIL=25, SKIP=21, parsing_errors=0
- s2-intermediate: recursos=167, PASS=483, FAIL=20, SKIP=21, parsing_errors=0
- s3-hardened: recursos=170, PASS=546, FAIL=10, SKIP=21, parsing_errors=0

## Resultados Trivy

- s1-baseline: 16 misconfigurations (CRITICAL=6, HIGH=1, MEDIUM=3, LOW=6, UNKNOWN=0)
- s2-intermediate: 11 misconfigurations (CRITICAL=4, HIGH=2, MEDIUM=1, LOW=4, UNKNOWN=0)
- s3-hardened: 5 misconfigurations (CRITICAL=0, HIGH=2, MEDIUM=0, LOW=3, UNKNOWN=0)

## Limitacoes metodologicas

1. Nao houve terraform apply nem implantacao na AWS.
2. Testes com provedores simulados nao comprovam operacao real.
3. PASS do scanner nao equivale a conformidade PCI DSS.
4. Os cenarios possuem quantidades diferentes de recursos e verificacoes.
5. O escopo de varredura Checkov inclui componentes compartilhados.
6. Regras podem apresentar limitacoes na interpretacao de expressoes
   dinamicas e relacionamentos entre recursos Terraform.
7. A configuracao declarada nao comprova eficacia operacional.
8. A cobertura do PCI DSS depende de controles tecnicos,
   administrativos e organizacionais complementares.
9. Achados de ferramentas diferentes nao devem ser somados
   como se fossem vulnerabilidades independentes.
10. A matriz PCI DSS deve ser validada com a documentacao oficial.

## Interpretacao

A reducao de ocorrencias de falha nos cenarios mais endurecidos
constitui evidencia de melhoria na avaliacao estatica dos controles
selecionados, mas nao demonstra conformidade integral com PCI DSS.

## Pendencias

- Revisao do mapeamento PCI DSS v4.0.1.
- Analise qualitativa das falhas remanescentes.
- Revisao de severidade e possiveis sobreposicoes entre scanners.
- Validacao das afirmacoes de seguranca presentes no TCC.
