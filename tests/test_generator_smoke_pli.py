import json
import subprocess
import sys
from pathlib import Path


def test_pli_generator_cli_smoke(tmp_path: Path) -> None:
    output = tmp_path / "out.pli"
    report = tmp_path / "report.json"

    subprocess.run(
        [
            sys.executable,
            "tools/generate_pli.py",
            "--target-lines",
            "5000",
            "--output",
            str(output),
            "--report",
            str(report),
        ],
        check=True,
    )

    assert output.exists()
    assert report.exists()

    data = json.loads(report.read_text(encoding="utf-8"))
    assert data["target_lines"] == 5000
    assert data["actual_lines"] >= 5000
    assert data["families_count"] > 0
