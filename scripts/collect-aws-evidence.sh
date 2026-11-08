#!/usr/bin/env bash
# Coleta evidências DA CONTA AWS após o apply (conformidade em runtime).
# Requer: aws cli autenticado na conta do laboratório. Somente leitura.
# Uso: ./scripts/collect-aws-evidence.sh s3-hardened sa-east-1
set -uo pipefail

SCENARIO="${1:-s3-hardened}"
REGION="${2:-sa-east-1}"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="evidence/${SCENARIO}/aws-${TS}"
mkdir -p "${OUT}"

q() { # q <arquivo> <comando aws...>
  local f="$1"; shift
  "$@" --region "${REGION}" --output json > "${OUT}/${f}" 2>"${OUT}/${f}.err" || echo "falhou: ${f} (ver .err)"
}

q config-compliance-by-rule.json aws configservice describe-compliance-by-config-rule
q config-noncompliant-detail.json aws configservice get-compliance-details-by-config-rule \
  --config-rule-name "tcc-pci-${SCENARIO%%-*}-rds-storage-encrypted" --compliance-types NON_COMPLIANT
q securityhub-standards.json aws securityhub get-enabled-standards
q securityhub-pci-failed.json aws securityhub get-findings \
  --filters '{"ComplianceStatus":[{"Value":"FAILED","Comparison":"EQUALS"}],"RecordState":[{"Value":"ACTIVE","Comparison":"EQUALS"}],"GeneratorId":[{"Value":"pci-dss","Comparison":"PREFIX"}]}' \
  --max-items 500
q guardduty-detectors.json aws guardduty list-detectors
q cloudtrail-status.json aws cloudtrail describe-trails
q kms-keys.json aws kms list-aliases
q waf-acls.json aws wafv2 list-web-acls --scope REGIONAL
q rds-instances.json aws rds describe-db-instances
q ecr-scan-config.json aws ecr get-registry-scanning-configuration
q accessanalyzer.json aws accessanalyzer list-analyzers

( cd "${OUT}" && sha256sum ./* > SHA256SUMS.txt )
echo "Evidências AWS em ${OUT}"
