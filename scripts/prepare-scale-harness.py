#!/usr/bin/env python3
"""Configure the pinned benchmark harness for the matched checkout workload."""
import re
import sys
from pathlib import Path

script, sha = Path(sys.argv[1]), sys.argv[2]
if not re.fullmatch(r"[a-f0-9]{40}", sha):
    raise SystemExit("Expected a generated workload commit SHA")
text = script.read_text()
for variable in ("SMOKE_SHA", "BENCH_BASE", "BENCH_HEAD"):
    text, count = re.subn(rf"^{variable}=[0-9a-f]{{40}}.*$", f"{variable}={sha}", text, flags=re.M)
    if count != 1:
        raise SystemExit(f"Expected one pinned commit for {variable}")

for before, after in [
    ("--files-to-mutate App/Cart.swift", "--files-to-mutate App/CheckoutPolicies.swift --operators RelationalOperatorReplacement"),
    ("cmd+=(App/App/Cart.swift)", "cmd+=(App/App/CheckoutPolicies.swift --config capacity.xcmutate.yml)"),
]:
    if text.count(before) != 1:
        raise SystemExit(f"Expected one harness command containing {before!r}")
    text = text.replace(before, after)
script.write_text(text)
