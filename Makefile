.PHONY: help install sync fmt lint format-check typecheck test check generate-cbl generate-pli generate-all validate-cbl validate-pli validate-all clean distclean

.DEFAULT_GOAL := help

UV     ?= uv
PYTHON := $(UV) run python
RUFF   := $(UV) run ruff
MYPY   := $(UV) run mypy

##@ Help

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }' $(MAKEFILE_LIST)

##@ Development

install: ## Create the environment, install locked deps, and enable hooks
	$(UV) sync --locked
	$(UV) run pre-commit install

sync: ## Sync the environment with uv.lock
	$(UV) sync --locked

fmt: ## Auto-fix lint issues and reformat
	$(RUFF) check --fix src tests
	$(RUFF) format src tests

lint: ## Run the linter (ruff)
	$(RUFF) check src tests

format-check: ## Check formatting (ruff)
	$(RUFF) format --check src tests

typecheck: ## Run the type checker (mypy, strict)
	$(MYPY)

test: ## Run the test suite with coverage
	$(UV) run pytest

check: lint format-check typecheck test ## Run all non-mutating checks

##@ Generation

generate-cbl: ## Generate the 1,000,000-line COBOL program
	$(PYTHON) -m mf_code_gen.generate_cbl --target-lines 1000000 --output generated/mega_syntax_exerciser_cbl.cbl --report validation/coverage_report_cbl.json

generate-pli: ## Generate the 1,000,000-line PL/I program
	$(PYTHON) -m mf_code_gen.generate_pli --target-lines 1000000 --output generated/mega_syntax_exerciser_pli.pli --report validation/coverage_report_pli.json

generate-all: generate-cbl generate-pli ## Generate both programs

##@ Validation

validate-cbl: ## Validate the COBOL output (line count + SHA-256)
	./tools/validate_outputs_cbl.sh generated/mega_syntax_exerciser_cbl.cbl validation/coverage_report_cbl.json

validate-pli: ## Validate the PL/I output (line count + SHA-256)
	./tools/validate_outputs_pli.sh generated/mega_syntax_exerciser_pli.pli validation/coverage_report_pli.json

validate-all: validate-cbl validate-pli ## Validate both outputs

##@ Cleanup

clean: ## Remove generated outputs, reports, and caches
	rm -f generated/mega_syntax_exerciser_cbl.cbl generated/mega_syntax_exerciser_pli.pli
	rm -f validation/coverage_report.json validation/coverage_report_cbl.json validation/coverage_report_pli.json
	rm -rf .pytest_cache .mypy_cache .ruff_cache htmlcov .coverage coverage.xml
	find . -name '__pycache__' -type d -exec rm -rf {} + 2>/dev/null || true

distclean: clean ## Remove generated outputs and the virtual environment
	rm -rf .venv build dist *.egg-info
