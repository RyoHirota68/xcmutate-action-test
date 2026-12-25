#!/usr/bin/env python3
"""Validate exactly matched and detected mutants before accepting timing results."""
import json
import sys
from pathlib import Path


def load(path):
    return json.loads(path.read_text())


def mutation(line, before, after):
    return (line, before.strip(), after.strip())


out, count = Path(sys.argv[1]), int(sys.argv[2])
results = {}
reference = None
for configuration in ("muter", "xcmutate", "xcmutate-shared"):
    run = out / "runs" / f"smoke-{configuration}-1"
    timing = load(run / "run.json")
    if timing["exitStatus"]:
        raise SystemExit(f"{configuration} exited with {timing['exitStatus']}")
    if configuration == "muter":
        report = load(run / "muter.json")
        observed = []
        for file in report["fileReports"]:
            for item in file["appliedOperators"]:
                point, snapshot = item["mutationPoint"], item["mutationSnapshot"]
                if Path(point["filePath"]).name != "CheckoutPolicies.swift" or item["testSuiteOutcome"] != "failed":
                    raise SystemExit(f"Unexpected Muter location or outcome: {item}")
                observed.append(mutation(point["position"]["line"], snapshot["before"], snapshot["after"]))
    else:
        report = load(run / "xcmutate.json")
        if report["interrupted"] or report["baseline"]["testCount"] < count:
            raise SystemExit(f"{configuration} was interrupted or ran fewer than {count} tests")
        observed = []
        for item in report["results"]:
            mutant = item["mutant"]
            if Path(mutant["file"]).name != "CheckoutPolicies.swift" or item["status"] != "Killed":
                raise SystemExit(f"Unexpected xcmutate location or outcome: {item}")
            observed.append(mutation(mutant["start"]["line"], mutant["original"], mutant["replacement"]))

    distinct = set(observed)
    if len(observed) != count or len(distinct) != count:
        raise SystemExit(f"{configuration} evaluated {len(observed)} mutants ({len(distinct)} distinct), expected {count}")
    if any(before != "==" or after != "!=" for _, before, after in distinct):
        raise SystemExit(f"{configuration} produced an unexpected operator change")
    if reference is not None and distinct != reference:
        raise SystemExit(f"{configuration} evaluated a different set of mutations")
    reference = distinct
    results[configuration] = round(timing["end"] - timing["start"], 3)

(out / "verified.json").write_text(json.dumps({"count": count, "seconds": results}, indent=2) + "\n")
print(f"All three configurations detected the same {count} equality mutants.")
