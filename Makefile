.PHONY: venv install-dev fmt lint typecheck test check generate-cbl generate-pli generate-all validate-cbl validate-pli validate-all clean

venv:
	python3 -m venv .venv

install-dev: venv
	.venv/bin/python -m pip install --upgrade pip && .venv/bin/python -m pip install -e '.[dev]'

fmt:
	.venv/bin/ruff format tools tests

lint:
	.venv/bin/ruff check tools tests

typecheck:
	.venv/bin/python -m mypy tests

test:
	.venv/bin/python -m pytest

check: fmt lint typecheck test

generate-cbl:
	.venv/bin/python tools/generate_cbl.py --target-lines 1000000 --output generated/mega_syntax_exerciser_cbl.cbl --report validation/coverage_report_cbl.json

validate-cbl:
	./tools/validate_outputs_cbl.sh generated/mega_syntax_exerciser_cbl.cbl validation/coverage_report_cbl.json

generate-pli:
	.venv/bin/python tools/generate_pli.py --target-lines 1000000 --output generated/mega_syntax_exerciser_pli.pli --report validation/coverage_report_pli.json

validate-pli:
	./tools/validate_outputs_pli.sh generated/mega_syntax_exerciser_pli.pli validation/coverage_report_pli.json

generate-all: generate-cbl generate-pli

validate-all: validate-cbl validate-pli

clean:
	rm -f generated/mega_syntax_exerciser_cbl.cbl generated/mega_syntax_exerciser_pli.pli
	rm -f validation/coverage_report.json validation/coverage_report_cbl.json validation/coverage_report_pli.json
