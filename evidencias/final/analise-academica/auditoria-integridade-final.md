# Auditoria de integridade das evidências

- Data UTC: 2026-11-08T20:54:54.023668+00:00
- Commit de referência: `f6ee3473d82bf492616eed73eab9b7c22b7679e9`
- Arquivos preparados inventariados: 84
- Manifesto acadêmico original: 24/24 hashes válidos
- Manifesto de fechamento: 11/11 hashes válidos
- Manifesto comparativo: 52 hashes válidos e 3 divergências

## Divergências históricas

Os seguintes arquivos não correspondem aos hashes registrados
no manifesto comparativo:

- `bootstrap/main.tf`
- `modules/data/outputs.tf`
- `evidencias/comparativo/resumo.csv`

Os dois arquivos Terraform não apresentam diferenças locais
em relação ao commit de referência. A origem exata dos hashes
históricos divergentes não foi estabelecida.

O arquivo `resumo.csv` teve suas quebras de linha normalizadas
durante a preparação das evidências.

Os manifestos originais foram preservados.

## Escopo

O novo manifesto registra os bytes atuais dos arquivos
preparados para o Git no momento desta auditoria.

Ele não substitui os manifestos históricos nem comprova,
isoladamente, a conformidade PCI DSS.
