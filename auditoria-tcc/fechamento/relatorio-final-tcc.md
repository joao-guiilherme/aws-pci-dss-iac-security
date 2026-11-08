# Encerramento tecnico do experimento

## Escopo

Estudo de Infraestrutura como Codigo com Terraform, avaliando configuracoes de seguranca relacionadas ao PCI DSS em tres cenarios.

Nao houve terraform apply nem implantacao AWS.

## Resultados comparativos

| Cenario | Checkov PASS | Checkov FAIL | Checkov SKIP | Trivy FAIL |
|---|---:|---:|---:|---:|
| S1 | 355 | 25 | 21 | 16 |
| S2 | 483 | 20 | 21 | 11 |
| S3 | 546 | 10 | 21 | 5 |

Reducao de falhas Checkov S1-S3: 60.00%.

Reducao de falhas Trivy S1-S3: 68.75%.

Os valores foram transcritos dos resultados experimentais previamente registrados. Este procedimento nao executou novamente os scanners.

As contagens nao representam percentual de conformidade PCI DSS.

## Classificacao preliminar dos 28 itens

- EVIDENCIA_DECLARATIVA_IDENTIFICADA: 3
- EVIDENCIA_PARCIAL: 17
- NAO_DEMONSTRADO: 8

## Limites metodologicos

- A analise estatica identifica propriedades declaradas.
- A efetividade dos controles nao foi testada em producao.
- A correspondencia com procedimentos normativos nao foi integralmente validada.
- Politicas, processos, treinamento e operacao nao podem ser comprovados apenas com Terraform.
- Nao se declara certificacao ou conformidade PCI DSS.

## Conclusao

O experimento identificou reducao nas falhas reportadas pelas ferramentas entre os cenarios S1 e S3, evidenciando o potencial da IaC para incorporar controles tecnicos preventivos.

A aderencia declarativa nao e equivalente a conformidade integral com o PCI DSS.

## Pendencia documental explicita

A validacao normativa individual dos 28 itens permanece nao concluida. A matriz preserva as classificacoes preliminares e suas limitacoes.
