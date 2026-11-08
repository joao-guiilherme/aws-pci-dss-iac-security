# ADR-001 — Multi-AZ na réplica de leitura RDS

## Contexto

O cenário S3 Hardened utiliza uma instância primária
Amazon RDS PostgreSQL com Multi-AZ habilitado e uma
read replica destinada à distribuição de consultas.

O Checkov identifica CKV_AWS_157 na réplica porque
ela não possui Multi-AZ habilitado.

## Referência normativa

PCI DSS v4.0.1 — PCI Security Standards Council.

O PCI DSS não estabelece a obrigação específica de
habilitar Multi-AZ em cada instância Amazon RDS.

O requisito 12.10.1 contempla procedimentos de
continuidade e recuperação de negócios no contexto
do plano de resposta a incidentes.

## Decisão arquitetural

Manter Multi-AZ na instância primária do S3.

Manter a réplica de leitura sem Multi-AZ próprio,
considerando sua finalidade de escalabilidade.

A decisão deverá ser reavaliada caso a disponibilidade
independente da réplica seja definida como requisito
crítico do negócio.

## Resultado da avaliação

CKV_AWS_157:
- Instância primária S3: PASS.
- Réplica de leitura S3: FAIL.

A falha representa uma recomendação de disponibilidade
não atendida na réplica.

Não é correto classificar automaticamente essa falha
como descumprimento do PCI DSS v4.0.1.

## Limitações

A avaliação utiliza análise estática e Terraform Test,
sem implantação de recursos AWS.

Não foram realizados testes reais de failover,
recuperação, disponibilidade ou continuidade.

Este resultado não constitui certificação PCI DSS
nem comprovação de conformidade integral.
