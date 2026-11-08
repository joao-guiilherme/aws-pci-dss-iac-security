# Evolução dos achados estáticos entre S1, S2 e S3

## Resultados quantitativos

| Cenário | Recursos Checkov | Checkov FAIL | Trivy FAIL |
|---|---:|---:|---:|
| s1-baseline | 159 | 25 | 16 |
| s2-intermediate | 167 | 20 | 11 |
| s3-hardened | 170 | 10 | 5 |

## Variação de ocorrências

- Checkov: 25 para 10; redução de 60.00%.
- Trivy: 16 para 5; redução de 68.75%.

## Persistência das regras

- AUSENTE_NO_S3: 20 regras.
- PERSISTENTE: 7 regras.
- SURGIU_APOS_S1: 3 regras.

## Limitações da comparação

- Os cenários possuem quantidades diferentes de recursos.
- Os scanners podem apresentar cobertura distinta.
- Ausência de uma regra não comprova correção ou conformidade.
- Identificadores de recurso e localização não são equivalentes entre Checkov e Trivy.
- A comparação por recurso é exploratória; mudanças de caminho ou linha podem afetar a correspondência.
- Os achados são ocorrências de ferramentas, não requisitos PCI DSS.
- A análise não incluiu implantação em ambiente AWS.
