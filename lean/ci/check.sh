#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Import every source module, including those outside the two umbrella imports.
audit=$(mktemp -d)
trap 'rm -rf "$audit"' EXIT
python3 - > "$audit/Audit.lean" <<'PY'
from pathlib import Path
import re
import sys

failed = False
for root in ("Texas42", "Zora"):
    for path in [Path(root + ".lean"), *sorted(Path(root).rglob("*.lean"))]:
        print("import", ".".join(path.with_suffix("").parts))
        depth = 0
        for number, line in enumerate(path.read_text().splitlines(), 1):
            for match in re.finditer(r'/-|-\/|--|"(?:\\.|[^"\\])*"|[\w\']+', line):
                token = match.group()
                if depth:
                    depth += (token == "/-") - (token == "-/")
                elif token == "--":
                    break
                elif token == "/-":
                    depth = 1
                elif token in {"sorry", "admit", "native_decide"}:
                    print(f"{path}:{number}: forbidden {token}", file=sys.stderr)
                    failed = True
sys.exit(int(failed))
PY

targets=()
while read -r _ module; do
    targets+=("$module")
done < "$audit/Audit.lean"
lake build "${targets[@]}"
cat ci/Audit.lean >> "$audit/Audit.lean"
lake env lean "$audit/Audit.lean"
