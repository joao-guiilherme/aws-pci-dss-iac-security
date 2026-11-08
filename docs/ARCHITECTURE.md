# Arquitetura

```mermaid
flowchart TB
  Internet((Internet)) -->|443| WAF[WAFv2]
  WAF --> ALBpub[ALB público]
  Admin((VPN / rede admin)) -->|443 admin_cidrs| ALBint[ALB interno]

  subgraph VPC[VPC - 2 AZs]
    subgraph PUB[Subnets públicas]
      ALBpub
      NAT[NAT GW por AZ]
    end
    subgraph APP[Subnets de aplicação - privadas]
      ALBint
      ECS[ECS Fargate: checkout-gateway, payments-api, admin-api, query-api]
      VPCE[VPC endpoints: ECR, Logs, Secrets Manager, S3]
    end
    subgraph DATA[Subnets de dados - isoladas, sem rota default + NACL]
      RDS[(RDS PostgreSQL Multi-AZ + réplica)]
      REDIS[(ElastiCache Redis TLS+AUTH)]
    end
  end

  ALBpub --> ECS
  ALBint --> ECS
  ECS -->|5432| RDS
  ECS -->|6379| REDIS
  ECS --> VPCE
  ECS --> NAT --> Internet

  subgraph SEC[Baseline de segurança da conta]
    KMS[KMS CMKs por finalidade]
    CT[CloudTrail] --> S3A[(S3 auditoria)]
    CFG[AWS Config + regras PCI] --> S3A
    GD[GuardDuty]
    SH[Security Hub PCI v4.0.1 + FSBP]
    INS[Inspector - ECR]
    SNS[SNS alertas] 
  end
  GD --> SNS
  SH --> SNS
  CFG --> SNS
```

## Decisões principais

| Decisão | Motivo |
|---|---|
| 3 camadas de rede (public/app/data) | Segmentação do CDE; dados sem rota para a internet (PCI 1.x) |
| Um catálogo `services` + `for_each` | Elimina 4 arquivos quase idênticos do legado e a classe de bugs de copiar/colar (ex.: nome de target group duplicado) |
| Execution role e task role **por serviço** | Menor privilégio (PCI 7.2); o legado usava uma role única com `AmazonSSMReadOnlyAccess` |
| Senha do RDS gerenciada pelo RDS (Secrets Manager) | Não passa pelo state do Terraform |
| Segredos de aplicação como "containers" vazios | Material criptográfico fora do código e do state (PCI 3.6/3.7) |
| Regras de SG standalone, por referência de SG | Sem CIDRs soltos; sem ciclos de dependência |
| ALB interno realmente `internal` | No legado o "interno" era internet-facing restrito por IP |
| Apenas listener 443 | Reduz superfície; evita regra `0.0.0.0/0` na porta 80 |
| Deploy da aplicação fora do Terraform (`ignore_changes`) | Separação entre IaC (infra) e CD (release) |
| Backend S3 com lock nativo + KMS | State contém dados sensíveis: criptografado, versionado e com lock |
