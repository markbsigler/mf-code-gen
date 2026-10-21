"""Behavioural tests for the COBOL and PL/I generators."""

from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path
from types import ModuleType
from typing import cast

import pytest

import mf_code_gen.generate_cbl as generate_cbl
import mf_code_gen.generate_pli as generate_pli

GENERATORS = [
    pytest.param(generate_cbl, "cbl", "MEGA-SYNTAX-EXERCISER", id="cbl"),
    pytest.param(generate_pli, "pli", "MEGA_SYNTAX_EXERCISER", id="pli"),
]


def _generate(module: ModuleType, target: int) -> tuple[list[str], dict[str, object]]:
    """Call a generator module's ``generate`` with precise typing."""
    return cast("tuple[list[str], dict[str, object]]", module.generate(target))


def _meta_int(metadata: dict[str, object], key: str) -> int:
    value = metadata[key]
    assert isinstance(value, int)
    return value


def _meta_str(metadata: dict[str, object], key: str) -> str:
    value = metadata[key]
    assert isinstance(value, str)
    return value


@pytest.mark.parametrize(("module", "suffix", "program_id"), GENERATORS)
def test_generate_is_deterministic(module: ModuleType, suffix: str, program_id: str) -> None:
    """Identical inputs produce byte-identical output and metadata."""
    first_lines, first_meta = _generate(module, 5000)
    second_lines, second_meta = _generate(module, 5000)

    assert first_lines == second_lines
    assert first_meta == second_meta
    assert _meta_str(first_meta, "program_id") == program_id
    assert _meta_int(first_meta, "actual_lines") == len(first_lines)
    assert _meta_int(first_meta, "actual_lines") >= 5000

    digest = hashlib.sha256(("\n".join(first_lines) + "\n").encode("utf-8")).hexdigest()
    assert _meta_str(first_meta, "sha256") == digest


@pytest.mark.parametrize(("module", "suffix", "program_id"), GENERATORS)
def test_generate_covers_every_cluster_variant(
    module: ModuleType, suffix: str, program_id: str
) -> None:
    """The generated program rotates through all cluster variants."""
    _, metadata = _generate(module, 20000)

    families = metadata["families_covered"]
    assert isinstance(families, list)
    assert families == sorted(families)
    assert len(families) == _meta_int(metadata, "families_count")
    assert _meta_int(metadata, "families_count") > 0
    assert _meta_int(metadata, "cluster_variants") == 16
    assert _meta_int(metadata, "repeat_clusters") > 16


@pytest.mark.parametrize(("module", "suffix", "program_id"), GENERATORS)
def test_main_writes_output_and_report(
    module: ModuleType,
    suffix: str,
    program_id: str,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    """The CLI entry point writes both the program and the JSON report."""
    output = tmp_path / f"program.{suffix}"
    report = tmp_path / "report.json"
    monkeypatch.setattr(
        sys,
        "argv",
        [
            f"generate-{suffix}",
            "--target-lines",
            "2000",
            "--output",
            str(output),
            "--report",
            str(report),
        ],
    )

    assert module.main() == 0

    assert output.exists()
    assert report.exists()
    assert "Wrote" in capsys.readouterr().out


@pytest.mark.parametrize(("module", "suffix", "program_id"), GENERATORS)
def test_cli_defaults(module: ModuleType, suffix: str, program_id: str) -> None:
    """The default target is one million lines with conventional paths."""
    args = module.build_parser().parse_args([])

    assert args.target_lines == 1_000_000
    assert args.output.suffix == f".{suffix}"
    assert args.report.suffix == ".json"


def test_module_entrypoint(tmp_path: Path) -> None:
    """``python -m mf_code_gen.generate_cbl`` works without an installed script."""
    output = tmp_path / "out.cbl"
    report = tmp_path / "report.json"

    result = subprocess.run(
        [
            sys.executable,
            "-m",
            "mf_code_gen.generate_cbl",
            "--target-lines",
            "1200",
            "--output",
            str(output),
            "--report",
            str(report),
        ],
        check=True,
        capture_output=True,
        text=True,
    )

    assert output.exists()
    assert report.exists()
    assert "Wrote" in result.stdout
