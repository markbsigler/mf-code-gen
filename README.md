# mf-code-gen

A deterministic generator that produces **1,000,000+ line programs** in IBM COBOL and IBM PL/I, designed specifically for evaluating unit-testing and code-coverage tools.

## Why

Coverage-analysis tools need programs with rich, non-trivial branching to exercise their path-detection and MC/DC algorithms. Real production code is hard to share and rarely covers every language construct in one compilation unit. This project fills that gap with single, self-contained programs that:

- Exercise **107 COBOL construct families** and **26 PL/I construct families** (core language, EXEC SQL, EXEC CICS, preprocessor, and more)
- Contain **16 rotating cluster variants** with distinct branching topologies
- Ensure **both sides of every conditional** perform distinct data mutations
- Include deliberately **unreachable (dead) code** branches for tools that detect dead code
- Use **parameterised thresholds** so no two cluster instances are identical

## Target Environment

- **IBM Enterprise COBOL for z/OS 6.4** — both free-format and fixed-format source profiles.
- **IBM Enterprise PL/I for z/OS 6.2** — free-format source with `*PROCESS MARGINS(2,100) SOURCE;`.

## Project Structure

```text
mf-code-gen/
├── tools/
│   ├── generate_cbl.py            # Deterministic COBOL generator
│   ├── generate_pli.py            # Deterministic PL/I generator
│   ├── validate_outputs_cbl.sh    # COBOL line-count and SHA-256 validation
│   └── validate_outputs_pli.sh    # PL/I line-count and SHA-256 validation
├── tests/
│   ├── test_generator_smoke_cbl.py    # COBOL generator smoke test
│   └── test_generator_smoke_pli.py    # PL/I generator smoke test
├── generated/
│   ├── mega_syntax_exerciser_cbl.cbl  # Generated 1M+ line COBOL program
│   └── mega_syntax_exerciser_pli.pli  # Generated 1M+ line PL/I program
├── validation/
│   ├── coverage_report_cbl.json   # COBOL generation metadata & family inventory
│   └── coverage_report_pli.json   # PL/I generation metadata & family inventory
├── spec/
│   ├── construct_matrix_cbl.json  # COBOL scope definition
│   └── construct_matrix_pli.json  # PL/I scope definition
├── Makefile                       # Build, lint, test, and generate targets
├── pyproject.toml                 # Project metadata and tool configuration
└── AGENT.md                       # AI agent development guide
```

## Quick Start

### COBOL

```bash
# Generate the COBOL program (defaults to 1,000,000 target lines)
python3 tools/generate_cbl.py \
  --target-lines 1000000 \
  --output generated/mega_syntax_exerciser_cbl.cbl \
  --report validation/coverage_report_cbl.json

# Validate line count and SHA-256 checksum
./tools/validate_outputs_cbl.sh \
  generated/mega_syntax_exerciser_cbl.cbl \
  validation/coverage_report_cbl.json
```

### PL/I

```bash
# Generate the PL/I program (defaults to 1,000,000 target lines)
python3 tools/generate_pli.py \
  --target-lines 1000000 \
  --output generated/mega_syntax_exerciser_pli.pli \
  --report validation/coverage_report_pli.json

# Validate line count and SHA-256 checksum
./tools/validate_outputs_pli.sh \
  generated/mega_syntax_exerciser_pli.pli \
  validation/coverage_report_pli.json
```

### Generate Both

```bash
make generate-all    # generates COBOL and PL/I
make validate-all    # validates both
```

Both generators are fully deterministic — the same `--target-lines` value always produces the same output and checksum.

## COBOL Branching & Coverage Patterns

The 16 cluster variants are purpose-built for coverage-tool evaluation:

| Variant | Pattern | Key Feature |
| ------- | ------- | ----------- |
| v0 | Compound AND + arithmetic | 3-predicate AND with dual-arm mutations |
| v1 | Compound OR + string ops | 3-predicate OR with STRING/UNSTRING |
| v2 | Deep nested IF | 5-level nesting, every branch distinct |
| v3 | Multi-arm EVALUATE | 8+ WHEN arms with unique operations |
| v4 | Guard-clause chain | 5 sequential IF → GO TO EXIT patterns |
| v5 | MC/DC mixed AND/OR | 5-predicate compound conditions |
| v6 | State-dependent | Branches depend on cross-paragraph state |
| v7 | Boundary loops | PERFORM 0 TIMES, 1 TIME, N TIMES |
| v8 | Dead code | Contradictory conditions, never-set flags |
| v9 | File-status multi-way | 17-entry status decode table |
| v10 | Cascading EVALUATE ALSO | Triple-ALSO multi-dimension branching |
| v11 | Div-zero + overflow | Division-by-zero guard, max-value overflow |
| v12 | SEARCH boundary | First/last element, parameterised keys |
| v13 | 88-level multi-way | EVALUATE TRUE on 4 mode conditions |
| v14 | Ref-mod boundary | Position 1 and string-length edge cases |
| v15 | High cyclomatic | 6-way IF-ELSE chain + early-exit loop |

## PL/I Branching & Coverage Patterns

The 16 PL/I cluster variants mirror the COBOL design intent using PL/I syntax:

| Variant | Pattern | Key Feature |
| ------- | ------- | ----------- |
| v0 | Compound AND + arithmetic | 3-predicate `&` with dual-arm mutations |
| v1 | Compound OR + string ops | 3-predicate `\|` with TRANSLATE/TALLY |
| v2 | Deep nested IF | 5-level nesting, every branch distinct |
| v3 | Multi-arm SELECT(expr) | 8+ WHEN arms with unique operations |
| v4 | Guard-clause chain | 5 sequential IF → RETURN patterns |
| v5 | MC/DC mixed AND/OR | 5-predicate compound conditions |
| v6 | State-dependent | Branches depend on cross-procedure state |
| v7 | Boundary loops | DO 0 times, 1 time, WHILE immediate false |
| v8 | Dead code | Contradictory conditions, never-set flags |
| v9 | Condition SIGNAL | ON/SIGNAL/REVERT parameterised conditions |
| v10 | Nested SELECT | SELECT inside SELECT with OTHERWISE |
| v11 | Div-zero + overflow | ZERODIVIDE guard, FIXEDOVERFLOW handler |
| v12 | String boundary | SUBSTR first/last, VERIFY, INDEX edge cases |
| v13 | Mode-based SELECT | ORDINAL-style mode dispatch + compound OR |
| v14 | Pointer / BASED | ALLOCATE/FREE/NULL() guard patterns |
| v15 | High cyclomatic | 6-way IF-ELSE chain + DO WHILE with LEAVE |

## Customisation

```bash
# Generate a smaller COBOL program for quick smoke tests
python3 tools/generate_cbl.py --target-lines 50000 \
  --output generated/small.cbl --report validation/small_coverage_report_cbl.json

# Generate a smaller PL/I program
python3 tools/generate_pli.py --target-lines 50000 \
  --output generated/small.pli --report validation/small_coverage_report_pli.json
```

Both generators scale linearly — cluster count adjusts to hit the target while keeping all construct families and 16 variant types.

## Development

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -e '.[dev]'
```

| Command | Description |
| ------- | ----------- |
| `make fmt` | Auto-format with ruff |
| `make lint` | Lint checks |
| `make typecheck` | mypy strict mode |
| `make test` | Run pytest suite |
| `make check` | Lint + typecheck + test |
| `make generate-cbl` | Generate COBOL program |
| `make generate-pli` | Generate PL/I program |
| `make generate-all` | Generate both COBOL and PL/I |
| `make validate-cbl` | Validate COBOL output |
| `make validate-pli` | Validate PL/I output |
| `make validate-all` | Validate both outputs |

## Requirements

- Python 3.10+
- No runtime dependencies
- Dev dependencies (pytest, ruff, mypy) installed via `pip install -e '.[dev]'`

## Author

Mark B. Sigler
