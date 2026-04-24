# cobol-large

A deterministic generator that produces a **1,000,000+ line IBM COBOL program** designed specifically for evaluating unit-testing and code-coverage tools.

## Why

Coverage-analysis tools need programs with rich, non-trivial branching to exercise their path-detection and MC/DC algorithms. Real production COBOL is hard to share and rarely covers every language construct in one compilation unit. This project fills that gap with a single, self-contained program that:

- Exercises **107 COBOL construct families** (core language, EXEC SQL, EXEC CICS, COPY/REPLACING, Report Writer, JSON/XML, and more)
- Contains **16 rotating cluster variants** with distinct branching topologies
- Ensures **both sides of every conditional** perform distinct data mutations
- Includes deliberately **unreachable (dead) code** branches for tools that detect dead code
- Uses **parameterised thresholds** so no two cluster instances are identical

## Target Environment

**IBM Enterprise COBOL for z/OS 6.4** — both free-format and fixed-format source profiles.

## Project Structure

```text
cobol-large/
├── tools/
│   ├── generate_cobol.py        # Deterministic Python 3 generator
│   └── validate_outputs.sh      # Line-count and SHA-256 validation
├── generated/
│   └── mega_syntax_exerciser.cbl  # The generated 1M+ line program
├── validation/
│   └── coverage_report.json     # Generation metadata & family inventory
└── spec/
    └── construct_matrix.json    # Original scope definition
```

## Quick Start

```bash
# Generate the program (defaults to 1,000,000 target lines)
python3 tools/generate_cobol.py \
  --target-lines 1000000 \
  --output generated/mega_syntax_exerciser.cbl \
  --report validation/coverage_report.json

# Validate line count and SHA-256 checksum
./tools/validate_outputs.sh \
  generated/mega_syntax_exerciser.cbl \
  validation/coverage_report.json
```

The generator is fully deterministic — the same `--target-lines` value always produces the same output and checksum.

## Branching & Coverage Patterns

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

## Customisation

```bash
# Generate a smaller program for quick smoke tests
python3 tools/generate_cobol.py --target-lines 50000 \
  --output generated/small.cbl --report validation/small_report.json

# Generate a 2M-line program
python3 tools/generate_cobol.py --target-lines 2000000 \
  --output generated/mega2m.cbl --report validation/mega2m_report.json
```

The generator scales linearly — cluster count adjusts to hit the target while keeping all 107 construct families and 16 variant types.

## Requirements

- Python 3.8+
- No external dependencies

## Author

Mark B. Sigler
