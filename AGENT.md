# AGENT.md

## Project Purpose

This repository generates a deterministic, million-line COBOL program for coverage and branching evaluation.

Primary script: `tools/generate_cobol.py`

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
make generate
```

## Build and Validation

- Generate output:
  - `python tools/generate_cobol.py --target-lines 1000000 --output generated/mega_syntax_exerciser.cbl --report validation/coverage_report.json`
- Validate generated output:
  - `./tools/validate_outputs.sh generated/mega_syntax_exerciser.cbl validation/coverage_report.json`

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
