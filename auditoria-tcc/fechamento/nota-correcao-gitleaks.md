# Nota de correção da auditoria de segredos

## Contexto

O workflow de GitHub Actions do commit 033a15a
identificou duas ocorrências classificadas como
`sumologic-access-token` no inventário SHA-256.

## Tratamento

O inventário publicado foi convertido em um índice
de arquivos com referência ao commit histórico.

Os hashes individuais originais permanecem
registrados no commit 033a15a, preservando a
rastreabilidade histórica do experimento.

A classificação como falso positivo depende da
verificação do conteúdo e do contexto das ocorrências.

## Limitações

Esta correção não altera as evidências experimentais,
os resultados Checkov/Trivy ou a matriz PCI DSS.

O commit histórico permanece no repositório.

Não se declara conformidade PCI DSS a partir
dessa correção.
