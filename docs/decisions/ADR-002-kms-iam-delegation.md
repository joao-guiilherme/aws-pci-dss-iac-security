# ADR-002 — Delegação de permissões IAM em políticas KMS

## Contexto

O projeto utiliza políticas AWS KMS com delegação
de permissões à conta AWS por meio do principal:

arn:aws:iam::<account-id>:root

As políticas contêm:

- Effect: Allow
- Action: kms:*
- Resource: *

## Resultado do Checkov

Foram identificados os seguintes achados:

- CKV_AWS_109
- CKV_AWS_111
- CKV_AWS_356

Os achados ocorrem nos documentos de política KMS
do bootstrap e do módulo security-baseline.

## Experimento controlado

Foi criado um arquivo Terraform temporário contendo
somente:

1. Um aws_iam_policy_document com delegação à conta.
2. Uma aws_kms_key associada ao documento.

Resultado:

- Passed checks: 0
- Failed checks: 3
- Skipped checks: 0

As três regras foram reprovadas.

O experimento demonstra que o padrão mínimo de
delegação KMS é suficiente para reproduzir os achados.

## Interpretação

As regras utilizam análise de documentos IAM por meio
da biblioteca Cloudsplaining.

Em uma AWS KMS key policy, Resource = "*" refere-se
à chave à qual a política está associada.

O principal da conta AWS permite delegação de
permissões por meio de políticas IAM.

O experimento não demonstra as permissões efetivas
de usuários ou roles da conta.

Portanto, os achados não podem ser classificados
automaticamente como falsos positivos nem como
vulnerabilidades exploráveis comprovadas.

## Decisão

Manter temporariamente o padrão de delegação KMS.

Não reduzir permissões exclusivamente para obter
aprovação no scanner.

Registrar os achados como riscos que exigem análise
complementar das políticas IAM e dos controles
administrativos da conta.

## Relação com PCI DSS v4.0.1

A avaliação contribui para a discussão dos requisitos
de gerenciamento de chaves criptográficas e controle
de acesso baseado no menor privilégio.

A análise estática, isoladamente, não comprova
conformidade integral com o PCI DSS v4.0.1.

## Limitações

Não houve implantação de recursos AWS.

Não foram avaliadas permissões IAM efetivas,
SCPs, permission boundaries ou políticas de sessão.

Não foram executados testes reais de autorização
ou recuperação de chaves KMS.
