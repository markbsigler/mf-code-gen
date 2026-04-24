.PHONY: venv install-dev fmt lint typecheck test check generate validate

venv:
	python3 -m venv .venv

install-dev: venv
	. .venv/bin/activate && python -m pip install --upgrade pip && pip install -e '.[dev]'

fmt:
	. .venv/bin/activate && ruff format tools tests

lint:
	. .venv/bin/activate && ruff check tests

typecheck:
	. .venv/bin/activate && mypy tests

test:
	. .venv/bin/activate && pytest

check: lint typecheck test

generate:
	. .venv/bin/activate && python tools/generate_cobol.py --target-lines 1000000 --output generated/mega_syntax_exerciser.cbl --report validation/coverage_report.json

validate:
	./tools/validate_outputs.sh generated/mega_syntax_exerciser.cbl validation/coverage_report.json
