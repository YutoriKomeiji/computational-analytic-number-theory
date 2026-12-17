"""Generate exact Lean checks of A24's frozen Gershgorin row radii."""
import gzip
import hashlib
import json
import sys
from pathlib import Path

CERTIFICATE_SHA256 = "a9e09296316b4987d5697413d22609436f039867eee9630dbc0211ba58cae355"
ROW_COUNT = 100
ROWS_PER_BLOCK = 5


def generate(certificate: Path) -> str:
    if hashlib.sha256(certificate.read_bytes()).hexdigest() != CERTIFICATE_SHA256:
        raise ValueError("Unexpected certificate SHA-256")
    with gzip.open(certificate, "rt", encoding="utf-8") as source:
        matrix = json.load(source)["congruence_intervals"]
    if len(matrix) != ROW_COUNT or any(len(row) != ROW_COUNT for row in matrix):
        raise ValueError("Expected 100 by 100 intervals")
    output = [
        "import Lean",
        "",
        f"/- A24 v0.4g frozen congruence interval data, SHA-256 {CERTIFICATE_SHA256}. -/",
        "namespace A24FrozenRadii",
        "",
        "private def radius (intervals : List (Int × Int)) : Int :=",
        "  (intervals.map fun p => Int.ofNat (max p.1.natAbs p.2.natAbs)).sum",
        "",
        "private def classify (row : Int × Int × List (Int × Int)) : Int :=",
        "  let r := radius row.2.2",
        "  if r < row.1 then 1 else if row.2.1 < -r then -1 else 0",
    ]
    blocks = []
    for start in range(0, ROW_COUNT, ROWS_PER_BLOCK):
        name = f"block{start // ROWS_PER_BLOCK:02}"
        signs = []
        output.extend(["", f"private def {name} : List (Int × Int × List (Int × Int)) := ["])
        for i in range(start, start + ROWS_PER_BLOCK):
            lo, hi = matrix[i][i]
            pairs = [pair for j, pair in enumerate(matrix[i]) if i != j]
            output.append(f"  ({lo}, {hi}, [")
            for j, (lower, upper) in enumerate(pairs):
                if lower > upper:
                    raise ValueError(f"Reversed interval in row {i}")
                output.append(f"    ({lower}, {upper})" + ("," if j + 1 < len(pairs) else ""))
            output.append("  ])" + ("," if i + 1 < start + ROWS_PER_BLOCK else ""))
            signs.append("-1" if i < 6 else "1")
        output.extend([
            "]",
            "",
            "set_option maxRecDepth 32768 in",
            "set_option maxHeartbeats 1000000 in",
            f"private theorem {name}_signs : {name}.map classify = [{', '.join(signs)}] := by",
            "  decide",
        ])
        blocks.append(name)
    output.extend([
        "",
        "/-- All 100 signs after recomputing every radius from frozen off-diagonal intervals. -/",
        "theorem frozen_congruence_signs :",
        "    (" + " ++ ".join(f"{name}.map classify" for name in blocks) + ")",
        "      = List.replicate 6 (-1) ++ List.replicate 94 1 := by",
        "  rw [" + ", ".join(f"{name}_signs" for name in blocks) + "]",
        "  decide",
        "",
        "#print axioms frozen_congruence_signs",
        "",
        "end A24FrozenRadii",
    ])
    return "\n".join(output) + "\n"


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: generate_a24_radius_lean.py CERTIFICATE.json.gz OUTPUT.lean")
    with Path(sys.argv[2]).open("x", encoding="utf-8") as target:
        target.write(generate(Path(sys.argv[1])))
