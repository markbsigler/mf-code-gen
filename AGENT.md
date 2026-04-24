# AGENT.md

## Project Purpose

This repository generates deterministic, million-line COBOL and PL/I programs for coverage and branching evaluation.

Primary scripts: `tools/generate_cbl.py` and `tools/generate_pli.py`

## Python Environment

Use a local virtual environment at `.venv`.

### Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -e '.[dev]'
```

### Daily Commands

```bash
source .venv/bin/activate
make fmt
make lint
make typecheck
make test
make generate-cbl
```

## Build and Validation

- Generate COBOL output:
  - `python tools/generate_cbl.py --target-lines 1000000 --output generated/mega_syntax_exerciser_cbl.cbl --report validation/coverage_report_cbl.json`
- Validate COBOL output:
  - `./tools/validate_outputs_cbl.sh generated/mega_syntax_exerciser_cbl.cbl validation/coverage_report_cbl.json`
- Generate PL/I output:
  - `python tools/generate_pli.py --target-lines 1000000 --output generated/mega_syntax_exerciser_pli.pli --report validation/coverage_report_pli.json`
- Validate PL/I output:
  - `./tools/validate_outputs_pli.sh generated/mega_syntax_exerciser_pli.pli validation/coverage_report_pli.json`
- Generate all: `make generate-all`
- Validate all: `make validate-all`

## Code Style and Quality

- Formatting/linting: `ruff`
- Type checking: `mypy`
- Tests: `pytest`

Run all checks before committing:

```bash
make check
```

## Commit Guidance

- Use conventional commits.
- Keep commits focused and small.
- Do not commit `.venv`, large generated artifacts outside intended outputs, or local cache files.
