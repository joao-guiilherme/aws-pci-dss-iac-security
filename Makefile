# Uso: make <alvo> SCENARIO=s3-hardened
SCENARIO ?= s3-hardened
PROFILE  := profiles/$(SCENARIO).tfvars
STACK    := stack
TF       := terraform -chdir=$(STACK)

.PHONY: help init fmt validate lint scan policy test plan evidence compare all-scenarios

help: ## Lista os alvos
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

init: ## terraform init sem backend (analise estatica/testes sem credenciais)
	$(TF) init -backend=false -input=false

fmt: ## Formata todo o codigo
	terraform fmt -recursive

validate: init ## terraform fmt -check + validate
	terraform fmt -recursive -check
	$(TF) validate

lint: ## tflint
	tflint --init && tflint --recursive

scan: ## checkov + trivy no cenario escolhido
	checkov -d . --framework terraform --var-file $(PROFILE) --quiet --compact
	trivy config --tf-vars $(PROFILE) $(STACK)

test: init ## terraform test (providers mock, sem credenciais) no cenario escolhido
	$(TF) test -filter=tests/$(subst -,_,$(SCENARIO)).tftest.hcl -var-file=../$(PROFILE)
	$(TF) test -filter=tests/validation.tftest.hcl -var-file=../$(PROFILE)

plan: ## plan real (exige credenciais e backend configurado) + conftest
	$(TF) plan -var-file=../$(PROFILE) -out=tfplan
	$(TF) show -json tfplan > $(STACK)/plan.json
	conftest test $(STACK)/plan.json -p policy

evidence: ## Executa a bateria completa e grava evidencias em evidence/<cenario>/<timestamp>
	./scripts/run-checks.sh $(SCENARIO)

all-scenarios: ## Evidencias dos 3 cenarios + comparativo
	for s in s1-baseline s2-intermediate s3-hardened; do ./scripts/run-checks.sh $$s; done
	python3 scripts/compare_scenarios.py

compare: ## Gera tabela comparativa a partir das evidencias
	python3 scripts/compare_scenarios.py
