#!/usr/bin/env bash
# Executa a bateria de verificações de segurança para UM cenário e grava evidências
# rastreáveis (saídas das ferramentas + versões + hash do commit + SHA-256 dos arquivos).
# Uso: ./scripts/run-checks.sh s3-hardened
set -uo pipefail

SCENARIO="${1:-s3-hardened}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="profiles/${SCENARIO}.tfvars"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${ROOT}/evidence/${SCENARIO}/${TS}"
mkdir -p "${OUT}"
cd "${ROOT}"

[[ -f "${PROFILE}" ]] || { echo "Perfil não encontrado: ${PROFILE}"; exit 2; }

SUMMARY="${OUT}/summary.csv"
echo "check,status,exit_code,artifact" > "${SUMMARY}"

have() { command -v "$1" >/dev/null 2>&1; }

# run <nome> <artefato> <comando...>
run() {
  local name="$1" artifact="$2"; shift 2
  echo ">> ${name}"
  "$@" > "${OUT}/${artifact}" 2> "${OUT}/${artifact}.stderr"
  local rc=$?
  local status="PASS"

  if [[ ${rc} -ne 0 ]]; then
    status="FAIL"

    # Checkov: codigo 1 indica verificacoes de seguranca reprovadas.
    # Outros codigos permanecem como falha de execucao.
    if [[ "${name}" == "checkov" && ${rc} -eq 1 ]]; then
      if python3 - "${OUT}/${artifact}" <<'CHECKOV_JSON'
import json
import sys

try:
    with open(sys.argv[1], encoding="utf-8") as f:
        data = json.load(f)

    reports = data if isinstance(data, list) else [data]

    valid = (
        len(reports) > 0
        and all(
            isinstance(report, dict)
            and isinstance(report.get("results"), dict)
            and isinstance(report.get("results", {}).get("failed_checks"), list)
            for report in reports
        )
        and any(report["results"]["failed_checks"] for report in reports)
    )

    sys.exit(0 if valid else 1)
except (OSError, ValueError, TypeError):
    sys.exit(1)
CHECKOV_JSON
      then
        status="FINDINGS"
      fi
    fi
  fi

  echo "${name},${status},${rc},${artifact}" >> "${SUMMARY}"
}

skip() { echo "$1,SKIPPED,-,ferramenta ausente" >> "${SUMMARY}"; echo ">> $1 (ferramenta ausente, ignorado)"; }

# ------------------------------------------------------------- metadados
{
  echo "scenario=${SCENARIO}"
  echo "timestamp_utc=${TS}"
  echo "git_commit=$(git rev-parse HEAD 2>/dev/null || echo n/a)"
  echo "git_dirty=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  echo "profile_sha256=$(sha256sum "${PROFILE}" | cut -d' ' -f1)"
  for t in terraform tflint checkov trivy conftest gitleaks; do
    if have "$t"; then echo "${t}_version=$("$t" --version 2>&1 | head -1)"; else echo "${t}_version=ausente"; fi
  done
} > "${OUT}/metadata.env"

# ------------------------------------------------------------- 1) qualidade/validação
if have terraform; then
  run "terraform-fmt"      fmt.txt        terraform fmt -recursive -check -diff
  run "terraform-init"     init.txt       terraform -chdir=stack init -backend=false -input=false
  run "terraform-validate" validate.txt   terraform -chdir=stack validate -json
  run "terraform-test"     test.txt       terraform -chdir=stack test \
        -filter="tests/${SCENARIO//-/_}.tftest.hcl" -var-file="../${PROFILE}"
else skip terraform; fi

if have tflint; then
  run "tflint" tflint.txt bash -c 'tflint --init >/dev/null 2>&1 && tflint --recursive --format json'
else
  skip tflint
fi

# ------------------------------------------------------------- 2) SAST de IaC
if have checkov; then
  run "checkov" checkov.json checkov -d . --framework terraform --var-file "${PROFILE}" \
      --output json 
else skip checkov; fi

if have trivy; then
  run "trivy-config" trivy.json trivy config --tf-vars "${PROFILE}" --format json stack
else skip trivy; fi

# ------------------------------------------------------------- 3) Segredos
have gitleaks && run "gitleaks" gitleaks.json gitleaks detect --no-banner --report-format json --report-path /dev/stdout || skip gitleaks

# ------------------------------------------------------------- 4) Testes unitarios das politicas Rego
if have conftest; then
  run "conftest-unit" conftest-unit.txt conftest verify -p policy
else
  skip conftest-unit
fi

# ------------------------------------------------------------- 4) Policy-as-code sobre o plan (exige credenciais)
if [[ -n "${TF_PLAN_JSON:-}" && -f "${TF_PLAN_JSON}" ]] && have conftest; then
  run "conftest" conftest.json conftest test "${TF_PLAN_JSON}" -p policy --output json
else
  echo "conftest,SKIPPED,-,defina TF_PLAN_JSON=<plan.json> (veja Makefile: plan)" >> "${SUMMARY}"
fi

# ------------------------------------------------------------- 5) Manifesto de integridade
( cd "${OUT}" && sha256sum ./* > SHA256SUMS.txt )
ln -sfn "${TS}" "${ROOT}/evidence/${SCENARIO}/latest"

echo
echo "Evidências em: ${OUT}"
column -s, -t "${SUMMARY}" 2>/dev/null || cat "${SUMMARY}"
exit 0
