# AGENT.md

## Project Purpose

This repository generates deterministic, million-line COBOL and PL/I programs for coverage and branching evaluation.

Primary modules: `src/mf_code_gen/generate_cbl.py` and `src/mf_code_gen/generate_pli.py`.

## Python Environment

Dependencies are managed with [uv](https://docs.astral.sh/uv/) and pinned in `uv.lock`.
The virtual environment lives at `.venv` and is managed by uv — do not create it with `python -m venv` or install packages with pip.

### Setup

```bash
make install     # uv sync --locked && uv run pre-commit install
```

### Daily Commands

```bash
make fmt          # auto-fix and format
make lint         # ruff
make typecheck    # mypy (strict)
make test         # pytest with coverage
make check        # all non-mutating checks
make generate-cbl
```

## Build and Validation

- Generate COBOL output:
  - `uv run generate-cobol --target-lines 1000000 --output generated/mega_syntax_exerciser_cbl.cbl --report validation/coverage_report_cbl.json`
- Validate COBOL output:
  - `./tools/validate_outputs_cbl.sh generated/mega_syntax_exerciser_cbl.cbl validation/coverage_report_cbl.json`
- Generate PL/I output:
  - `uv run generate-pli --target-lines 1000000 --output generated/mega_syntax_exerciser_pli.pli --report validation/coverage_report_pli.json`
- Validate PL/I output:
  - `./tools/validate_outputs_pli.sh generated/mega_syntax_exerciser_pli.pli validation/coverage_report_pli.json`
- Generate all: `make generate-all`
- Validate all: `make validate-all`

## Code Style and Quality

- Formatting/linting: `ruff`
- Type checking: `mypy` (strict, over `src` and `tests`)
- Tests: `pytest` with branch coverage

Run all checks before committing:

```bash
make check
```

## Commit Guidance

- Use conventional commits.
- Keep commits focused and small.
- Do not commit `.venv`, large generated artifacts outside intended outputs, or local cache files.
- Never edit files under `src/mf_code_gen/` to change generated program text without updating the corresponding tests.
