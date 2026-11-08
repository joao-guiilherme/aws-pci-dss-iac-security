# AWS Well-Architected Framework - como o código atende cada pilar

| Pilar | Práticas implementadas | Onde |
|---|---|---|
| **Segurança** | CMKs com rotação; IAM por serviço; segredos no Secrets Manager; criptografia em repouso/trânsito; WAF; GuardDuty; Security Hub; Config; CloudTrail com validação; camadas de rede; SG por referência; NACL de dados | `modules/security-baseline`, `modules/data`, `modules/edge`, `modules/workload` |
| **Confiabilidade** | 2 AZs; NAT por AZ; RDS Multi-AZ + réplica; Redis com failover; ALB multi-AZ; circuit breaker com rollback no ECS; autoscaling; backups 35 dias; deletion protection | `network`, `data`, `workload` |
| **Excelência operacional** | Tudo como código; testes (`terraform test`); CI; tags padrão; alarmes e eventos; Container Insights; evidências versionadas | `.github/workflows`, `stack/tests`, `scripts` |
| **Eficiência de performance** | Fargate com dimensionamento por serviço; autoscaling por CPU; réplica de leitura para o query-api; VPC endpoints (menos hops/NAT) | `workload`, `data`, `network` |
| **Otimização de custos** | Perfis com `nat_per_az`, Multi-AZ e réplica desligáveis; lifecycle de logs (Glacier) e de imagens ECR; storage autoscaling; tag `Scenario` para alocação | `profiles/`, `edge`, `workload` |
| **Sustentabilidade** | Fargate (utilização compartilhada), Graviton para banco (`db.t4g`), expiração de logs/imagens, autoscaling in | `data`, `workload` |

**Trade-offs assumidos (documente no TCC):** segurança x custo (NAT por AZ, Multi-AZ, endpoints de interface
têm custo fixo); segurança x operabilidade (readonly root filesystem pode exigir ajustes na aplicação);
logs de ALB só suportam SSE-S3.
